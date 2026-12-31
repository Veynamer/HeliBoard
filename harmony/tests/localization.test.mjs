import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { test } from 'node:test';
import { EMOJI_CATEGORIES } from '../entry/src/main/ets/core/EmojiData.ts';
import { INTERFACE_LANGUAGES } from '../entry/src/main/ets/core/InterfaceLanguages.ts';
import { APP_VERSION, APP_BUNDLE } from '../entry/src/main/ets/core/AppInfo.ts';

const root = new URL('../', import.meta.url);
const read = path => readFile(new URL(path, root), 'utf8');
const strings = async folder => JSON.parse(await read('entry/src/main/resources/' + folder + '/element/string.json')).string;
const placeholders = value => [...value.matchAll(/%(?:\d+\$)?[sdif]/g)].map(match => match[0]).sort();

test('English fallback and Russian resources have unique keys and matching format arguments', async () => {
    const base = await strings('base');
    const translated = await strings('ru');
    const english = new Map(base.map(entry => [entry.name, entry.value]));
    const russian = new Map(translated.map(entry => [entry.name, entry.value]));
    assert.equal(english.size, base.length);
    assert.equal(russian.size, translated.length);
    assert.deepEqual([...english.keys()].sort(), [...russian.keys()].sort());
    for (const [name, value] of english) {
        assert.ok(value.length > 0, name);
        assert.ok(russian.get(name).length > 0, name);
        assert.deepEqual(placeholders(value), placeholders(russian.get(name)), name);
    }
});

test('all application string references and emoji accessibility labels resolve', async () => {
    const entries = [...await strings('base'), ...JSON.parse(await read('AppScope/resources/base/element/string.json')).string];
    const names = new Set(entries.map(entry => entry.name));
    for (const file of await readdir(new URL('entry/src/main/ets/', root), { recursive: true })) {
        if (!file.endsWith('.ets')) continue;
        const source = await read('entry/src/main/ets/' + file);
        for (const match of source.matchAll(/app[.]string[.]([^']+)'/g)) {
            assert.ok(names.has(match[1]), file + ': ' + match[1]);
        }
    }
    for (const category of EMOJI_CATEGORIES) {
        assert.ok(names.has('emoji_' + category.id.toLowerCase()), category.id);
    }
});

test('settings use native resources and native app-language selection, without old promotional or container text', async () => {
    const panel = await read('entry/src/main/ets/components/SettingsPanel.ets');
    const languages = await read('entry/src/main/ets/components/LanguageSettings.ets');
    const index = await read('entry/src/main/ets/pages/Index.ets');
    assert.ok(panel.includes('i18n.System.setAppPreferredLanguage(language)'));
    assert.ok(languages.includes('INTERFACE_LANGUAGES'));
    assert.ok(panel.includes('NavPathStack'));
    for (const source of [panel, index]) {
        assert.doesNotMatch(source, /Droidmony|офлайн|Словари, автокоррекция|системные компоненты|подсветка и плавный/i);
    }
    assert.deepEqual(INTERFACE_LANGUAGES.map(language => language.id), ['default', 'en', 'ru']);
    assert.equal(new Set(INTERFACE_LANGUAGES.map(language => language.id)).size, INTERFACE_LANGUAGES.length);
});

test('runtime identity and version agree with HAP metadata', async () => {
    const { app } = JSON.parse(await read('AppScope/app.json5'));
    assert.equal(APP_VERSION, app.versionName);
    assert.equal(APP_BUNDLE, app.bundleName);
});
