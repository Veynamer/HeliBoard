import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { registerHooks, stripTypeScriptTypes } from 'node:module';
import { after, beforeEach, test } from 'node:test';
import { KeyboardOptions } from '../entry/src/main/ets/core/KeyboardOptions.ts';

const values = new Map();
let rejectFlush = false;
let flushes = 0;
let cached;
let beforeFlush;
let rejectLoad = false;
globalThis.heliboardPreferencesTest = {
    preferences: {
        removePreferencesFromCache: async () => { cached = undefined; },
        getPreferences: async () => {
            if (rejectLoad) throw new Error('Read failure');
            if (!cached) {
                const snapshot = new Map(values);
                cached = {
                    getSync: (key, fallback) => snapshot.has(key) ? snapshot.get(key) : fallback,
                    putSync: (key, value) => snapshot.set(key, value),
                    flush: async () => {
                        flushes++;
                        if (beforeFlush) await beforeFlush();
                        if (rejectFlush) throw new Error('Storage failure');
                        for (const [key, value] of snapshot) values.set(key, value);
                    }
                };
            }
            return cached;
        }
    },
    common: {}
};
const hook = registerHooks({
    resolve(specifier, context, nextResolve) {
        if (specifier.startsWith('@kit.')) {
            return { url: 'data:text/javascript,export const {preferences,common}=globalThis.heliboardPreferencesTest;', shortCircuit: true };
        }
        return nextResolve(specifier, context);
    },
    load(url, context, nextLoad) {
        if (url.endsWith('/settings/SettingsStore.ets')) {
            return { format: 'module', source: stripTypeScriptTypes(readFileSync(new URL(url), 'utf8')), shortCircuit: true };
        }
        return nextLoad(url, context);
    }
});
const { settingsStore } = await import('../entry/src/main/ets/settings/SettingsStore.ets');
beforeEach(async () => {
    values.clear();
    rejectFlush = false;
    flushes = 0;
    beforeFlush = undefined;
    rejectLoad = false;
    await settingsStore.reload({});
});
after(() => { hook.deregister(); delete globalThis.heliboardPreferencesTest; });

test('old preferences retain their values and new input options use defaults', async () => {
    values.set('numberRow', true);
    values.set('height', 1.1);
    values.set('language', 'en');
    await settingsStore.reload({});
    assert.equal(settingsStore.options.numberRow, true);
    assert.equal(settingsStore.options.height, 1.1);
    assert.equal(settingsStore.options.showHints, true);
    assert.equal(settingsStore.options.longPressDelay, 400);
    assert.equal(settingsStore.options.spaceSwipe, true);
    assert.equal(settingsStore.options.fontScale, 1);
    assert.equal(settingsStore.language, 'en');
});

test('all keyboard controls persist and reload without changing the keyboard or interface language', async () => {
    await settingsStore.saveLanguage('en');
    await settingsStore.saveInterfaceLanguage('ru');
    const options = new KeyboardOptions();
    options.numberRow = true;
    options.keyPreview = false;
    options.animations = false;
    options.showHints = false;
    options.spaceSwipe = false;
    options.fontScale = 1.15;
    options.height = 1.2;
    options.longPressDelay = 700;
    await settingsStore.save(options);
    await settingsStore.reload({});
    assert.deepEqual(settingsStore.options, options);
    assert.equal(settingsStore.language, 'en');
    assert.equal(settingsStore.interfaceLanguage, 'ru');
    assert.ok(flushes >= 3);
});

test('reset restores keyboard defaults without resetting either language', async () => {
    await settingsStore.saveLanguage('en');
    await settingsStore.saveInterfaceLanguage('ru');
    const options = new KeyboardOptions();
    options.longPressDelay = 800;
    await settingsStore.save(options);
    await settingsStore.save(new KeyboardOptions());
    await settingsStore.reload({});
    assert.deepEqual(settingsStore.options, new KeyboardOptions());
    assert.equal(settingsStore.language, 'en');
    assert.equal(settingsStore.interfaceLanguage, 'ru');
});

test('invalid numeric preferences cannot produce invalid keyboard geometry or timeouts', async () => {
    values.set('height', NaN);
    values.set('fontScale', Infinity);
    values.set('longPressDelay', -1000);
    await settingsStore.reload({});
    assert.equal(settingsStore.options.height, 1);
    assert.equal(settingsStore.options.fontScale, 1);
    assert.equal(settingsStore.options.longPressDelay, 200);
    const options = new KeyboardOptions();
    options.height = 999;
    options.fontScale = -1;
    options.longPressDelay = NaN;
    await settingsStore.save(options);
    assert.equal(settingsStore.options.height, 1.25);
    assert.equal(settingsStore.options.fontScale, 0.85);
    assert.equal(settingsStore.options.longPressDelay, 400);
});

test('write failures reject instead of claiming settings were saved', async () => {
    rejectFlush = true;
    await assert.rejects(settingsStore.save(new KeyboardOptions()), /Storage failure/);
});

test('returning from another process refreshes persisted settings instead of reusing the native cache', async () => {
    assert.equal(settingsStore.options.numberRow, false);
    values.set('numberRow', true);
    values.set('longPressDelay', 900);
    await settingsStore.reload({});
    assert.equal(settingsStore.options.numberRow, true);
    assert.equal(settingsStore.options.longPressDelay, 900);
});

test('failed writes restore the published options and cannot leak into a later unrelated write', async () => {
    const options = new KeyboardOptions();
    options.numberRow = true;
    rejectFlush = true;
    await assert.rejects(settingsStore.save(options), /Storage failure/);
    assert.equal(settingsStore.options.numberRow, false);
    rejectFlush = false;
    await settingsStore.saveLanguage('en');
    await settingsStore.reload({});
    assert.equal(settingsStore.options.numberRow, false);
    assert.equal(settingsStore.language, 'en');
});

test('writes publish new state only after flush and retain a private copy of requested options', async () => {
    let releaseFlush;
    let flushStarted;
    const started = new Promise(resolve => { flushStarted = resolve; });
    const blocked = new Promise(resolve => { releaseFlush = resolve; });
    beforeFlush = async () => { flushStarted(); await blocked; };
    const options = new KeyboardOptions();
    options.numberRow = true;
    const saved = settingsStore.save(options);
    options.numberRow = false;
    await started;
    assert.equal(settingsStore.options.numberRow, false);
    releaseFlush();
    await saved;
    assert.equal(settingsStore.options.numberRow, true);
});

test('queued saves and reloads cannot overtake each other or lose language changes', async () => {
    const options = new KeyboardOptions();
    options.fontScale = 1.15;
    await Promise.all([settingsStore.save(options), settingsStore.saveLanguage('en'),
        settingsStore.saveInterfaceLanguage('ru'), settingsStore.reload({})]);
    assert.equal(settingsStore.options.fontScale, 1.15);
    assert.equal(settingsStore.language, 'en');
    assert.equal(settingsStore.interfaceLanguage, 'ru');
});

test('a language-only save preserves settings changed by the other process since the last load', async () => {
    values.set('numberRow', true);
    await settingsStore.saveLanguage('en');
    await settingsStore.reload({});
    assert.equal(settingsStore.options.numberRow, true);
});

test('unsupported language identifiers are rejected without writing', async () => {
    await assert.rejects(settingsStore.saveLanguage('unknown'), /Unsupported/);
    await assert.rejects(settingsStore.saveInterfaceLanguage('unknown'), /Unsupported/);
    assert.equal(flushes, 0);
});

test('a failed load does not poison the queue and can be retried', async () => {
    rejectLoad = true;
    await assert.rejects(settingsStore.reload({}), /Read failure/);
    rejectLoad = false;
    await settingsStore.reload({});
    await settingsStore.saveLanguage('en');
    assert.equal(settingsStore.language, 'en');
});
