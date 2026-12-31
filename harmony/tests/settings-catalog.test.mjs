import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { KeyboardOptions } from '../entry/src/main/ets/core/KeyboardOptions.ts';
import { SETTINGS_CATALOG, SETTINGS_CATEGORIES, categoryTitle, settingSections, settingValue, changeSetting,
    searchSettings, searchLanguageSettings } from '../entry/src/main/ets/settings/SettingsCatalog.ts';

const resources = async locale => new Map(JSON.parse(await readFile(
    new URL('../entry/src/main/resources/' + locale + '/element/string.json', import.meta.url), 'utf8'))
    .string.map(entry => [entry.name, entry.value]));

test('every implemented keyboard option has one control and every category has a unique route', () => {
    assert.deepEqual(SETTINGS_CATALOG.map(setting => setting.id).sort(), Object.keys(new KeyboardOptions()).sort());
    assert.equal(new Set(SETTINGS_CATALOG.map(setting => setting.id)).size, SETTINGS_CATALOG.length);
    assert.equal(new Set(SETTINGS_CATEGORIES.map(category => category.route)).size, SETTINGS_CATEGORIES.length);
    for (const setting of SETTINGS_CATALOG) {
        assert.ok(SETTINGS_CATEGORIES.some(category => category.route === setting.route));
        assert.ok(settingSections(setting.route).includes(setting.section));
        assert.ok(setting.step > 0);
        assert.ok(setting.maximum > setting.minimum);
    }
});

test('catalogue labels exist in every bundled translation, including dynamic resource references', async () => {
    for (const locale of ['base', 'ru']) {
        const strings = await resources(locale);
        for (const setting of SETTINGS_CATALOG) {
            assert.ok(strings.has(setting.title), locale + ': ' + setting.title);
            assert.ok(strings.has(setting.section), locale + ': ' + setting.section);
        }
        for (const category of SETTINGS_CATEGORIES) assert.ok(strings.has(category.title));
    }
});

test('every control changes only its own option without mutating the source', () => {
    for (const setting of SETTINGS_CATALOG) {
        const original = new KeyboardOptions();
        const value = settingValue(original, setting.id) === setting.minimum ? setting.maximum : setting.minimum;
        const updated = changeSetting(original, setting.id, value);
        assert.equal(settingValue(updated, setting.id), value);
        for (const other of SETTINGS_CATALOG.filter(other => other.id !== setting.id)) {
            assert.equal(settingValue(updated, other.id), settingValue(original, other.id));
        }
        assert.deepEqual(original, new KeyboardOptions());
    }
});

test('numeric controls clamp to their documented range and snap to their step', () => {
    const options = new KeyboardOptions();
    assert.equal(changeSetting(options, 'height', 10000).height, 1.25);
    assert.equal(changeSetting(options, 'fontScale', -10).fontScale, 0.85);
    assert.equal(changeSetting(options, 'longPressDelay', 623).longPressDelay, 600);
    assert.equal(changeSetting(options, 'height', 113).height, 1.15);
    assert.throws(() => changeSetting(options, 'missing', 1), /Invalid/);
    assert.throws(() => changeSetting(options, 'height', NaN), /Invalid/);
    assert.throws(() => settingValue(options, 'missing'), /Unknown/);
});

test('search uses translated titles, sections and category names without English-only keywords', async () => {
    const english = await resources('base');
    const russian = await resources('ru');
    const find = (query, strings) => searchSettings(query, key => strings.get(key)).map(setting => setting.id);
    assert.deepEqual(find('keyboard height', english), ['height']);
    assert.deepEqual(find('  ВЫСОТА   клавиатуры  ', russian), ['height']);
    assert.deepEqual(find('appearance font', english), ['fontScale']);
    assert.deepEqual(find('height missing', english), []);
    assert.deepEqual(find('   ', english), []);
    assert.deepEqual(find('высота', english), []);
    assert.equal(categoryTitle('unknown'), 'settings');
    assert.deepEqual(settingSections('unknown'), []);
});

test('search handles diacritics without changing option identities or catalogue order', () => {
    const matches = searchSettings('tape', () => 'tapé');
    assert.deepEqual(matches.map(setting => setting.id), SETTINGS_CATALOG.map(setting => setting.id));
    assert.deepEqual(SETTINGS_CATALOG.map(setting => setting.route), [
        'preferences', 'preferences', 'preferences', 'preferences', 'appearance', 'appearance', 'appearance', 'advanced'
    ]);
});

test('app language and keyboard language queries lead to the language screen', async () => {
    const strings = await resources('ru');
    const translate = key => strings.get(key);
    assert.equal(searchLanguageSettings('язык приложения', translate), true);
    assert.equal(searchLanguageSettings('  приложения   язык  ', translate), true);
    assert.equal(searchLanguageSettings('русский', translate), true);
    assert.equal(searchLanguageSettings('высота', translate), false);
    assert.equal(searchLanguageSettings('   ', translate), false);
});
