import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { registerHooks, stripTypeScriptTypes } from 'node:module';
import { after, beforeEach, test } from 'node:test';
import { KeyboardOptions } from '../entry/src/main/ets/core/KeyboardOptions.ts';

const listeners = new Map();
const storage = new Map();
const launches = [];
const switches = [];
let panelHidden = 0;
let rejectLaunch = false;
let throwLaunch = false;
let reloads = 0;
let beforeSave = async () => {};
let rejectSave = false;
const panel = {
    resize: async () => {},
    setUiContent: async () => {},
    show: async () => {},
    hide: async () => { panelHidden++; }
};
const engine = {
    on: (type, listener) => listeners.set(type, listener),
    off: type => listeners.delete(type),
    createPanel: async () => panel,
    destroyPanel: async () => {}
};
const settingsStore = {
    options: new KeyboardOptions(),
    language: 'ru',
    open: async () => {},
    reload: async () => { reloads++; },
    save: async options => {
        await beforeSave();
        if (rejectSave) throw new Error('Storage failure');
        settingsStore.options = options.normalized();
    },
    saveLanguage: async language => { settingsStore.language = language; }
};
const context = {
    extensionAbilityInfo: { bundleName: 'io.github.veynamer.heliboard' },
    resourceManager: { getStringSync: name => name },
    startAbility: want => {
        if (throwLaunch) throw Object.assign(new Error('Synchronous rejection'), { code: 401 });
        if (rejectLaunch) return Promise.reject(Object.assign(new Error('Cannot launch'), { code: 16000053 }));
        launches.push(want);
        return Promise.resolve();
    }
};
globalThis.heliboardServiceTest = {
    inputMethodEngine: {
        ENTER_KEY_TYPE_UNSPECIFIED: 0,
        ENTER_KEY_TYPE_NEXT: 2,
        getInputMethodAbility: () => engine,
        PanelType: { SOFT_KEYBOARD: 0 },
        PanelFlag: { FLG_FIXED: 0 }
    },
    inputMethod: { switchCurrentInputMethodSubtype: async target => { switches.push(target); return true; } },
    display: {
        on: () => {},
        off: () => {},
        getDefaultDisplaySync: () => ({ width: 1080, height: 2280, densityPixels: 3 })
    },
    settingsStore
};
globalThis.AppStorage = { setOrCreate: (key, value) => storage.set(key, value), get: key => storage.get(key) };
globalThis.$r = name => ({ id: name });
const dataModule = source => 'data:text/javascript,' + encodeURIComponent(source);
const hook = registerHooks({
    resolve(specifier, context, nextResolve) {
        if (specifier.startsWith('@kit.')) {
            return { url: dataModule('export const { inputMethodEngine, inputMethod, display } = globalThis.heliboardServiceTest;'), shortCircuit: true };
        }
        if (specifier.endsWith('/settings/SettingsStore')) {
            return { url: dataModule('export const { settingsStore } = globalThis.heliboardServiceTest;'), shortCircuit: true };
        }
        return nextResolve(specifier, context);
    },
    load(url, context, nextLoad) {
        if (url.endsWith('/inputmethod/KeyboardService.ets')) {
            return { format: 'module', source: stripTypeScriptTypes(readFileSync(new URL(url), 'utf8')), shortCircuit: true };
        }
        return nextLoad(url, context);
    }
});
const { keyboardService } = await import('../entry/src/main/ets/inputmethod/KeyboardService.ets');
const settle = () => new Promise(resolve => setImmediate(resolve));
beforeEach(async () => {
    await keyboardService.stop();
    storage.clear();
    launches.length = 0;
    switches.length = 0;
    panelHidden = 0;
    rejectLaunch = false;
    throwLaunch = false;
    reloads = 0;
    beforeSave = async () => {};
    rejectSave = false;
    settingsStore.options = new KeyboardOptions();
    settingsStore.language = 'ru';
    keyboardService.start(context);
    await settle();
});
after(async () => {
    await keyboardService.stop();
    hook.deregister();
    delete globalThis.heliboardServiceTest;
    delete globalThis.AppStorage;
    delete globalThis.$r;
});

test('the language button changes layout, invalidates the UI and synchronizes the OS subtype', async () => {
    const revision = storage.get('keyboardRevision');
    keyboardService.press('language');
    await settle();
    assert.equal(keyboardService.model.language, 'en');
    assert.equal(keyboardService.model.rows()[0][0].value, 'q');
    assert.ok(storage.get('keyboardRevision') > revision);
    assert.equal(switches.at(-1).id, 'heliboard_en');
    keyboardService.press('language');
    assert.equal(keyboardService.model.rows()[0][0].value, 'й');
});

test('the native language switch changes the same keyboard model and saves its language', async () => {
    const revision = storage.get('keyboardRevision');
    listeners.get('setSubtype')({ id: 'heliboard_en' });
    await settle();
    assert.equal(keyboardService.model.language, 'en');
    assert.equal(settingsStore.language, 'en');
    assert.equal(keyboardService.model.rows()[0][0].value, 'q');
    assert.ok(storage.get('keyboardRevision') > revision);
    listeners.get('setSubtype')({ id: 'heliboard_ru_en' });
    await settle();
    assert.equal(keyboardService.model.language, 'ru');
    assert.equal(settingsStore.language, 'ru');
    assert.equal(keyboardService.model.rows()[0][0].value, 'й');
});

test('fallback menu selects the requested language instead of toggling it', async () => {
    keyboardService.selectLanguage('en');
    keyboardService.selectLanguage('en');
    await settle();
    assert.equal(keyboardService.model.language, 'en');
    assert.equal(settingsStore.language, 'en');
    assert.equal(switches.at(-1).id, 'heliboard_en');
    keyboardService.selectLanguage('ru');
    await settle();
    assert.equal(keyboardService.model.language, 'ru');
    assert.equal(switches.at(-1).id, 'heliboard_ru_en');
});

test('unknown system subtypes and unsupported fallback languages leave the active layout intact', () => {
    const revision = storage.get('keyboardRevision');
    listeners.get('setSubtype')({ id: 'another_keyboard' });
    keyboardService.selectLanguage('unsupported');
    assert.equal(keyboardService.model.language, 'ru');
    assert.equal(storage.get('keyboardRevision'), revision);
    assert.equal(switches.length, 0);
});

test('settings launch their own ability rather than refocusing the active test editor', async () => {
    keyboardService.openSettings();
    await settle();
    assert.deepEqual(launches, [{
        bundleName: 'io.github.veynamer.heliboard', moduleName: 'entry', abilityName: 'SettingsAbility'
    }]);
    assert.equal(panelHidden, 1);
});

test('a failed settings launch leaves the keyboard open and reports the failure', async () => {
    rejectLaunch = true;
    keyboardService.openSettings();
    await settle();
    assert.equal(panelHidden, 0);
    assert.equal(storage.get('keyboardError'), 'error_open_settings');
    assert.equal(storage.get('settingsLaunchCode'), '16000053');
});

test('a synchronous native settings launch exception is handled without hiding the keyboard', async () => {
    throwLaunch = true;
    await keyboardService.openSettings();
    assert.equal(panelHidden, 0);
    assert.equal(storage.get('keyboardError'), 'error_open_settings');
    assert.equal(storage.get('settingsLaunchCode'), '401');
});

test('settings launch uses the app identity even if runtime extension metadata is absent', async () => {
    const metadata = context.extensionAbilityInfo;
    delete context.extensionAbilityInfo;
    try {
        await keyboardService.openSettings();
        assert.equal(launches[0].bundleName, 'io.github.veynamer.heliboard');
        assert.equal(panelHidden, 1);
    } finally {
        context.extensionAbilityInfo = metadata;
    }
});

test('subtype switching works when runtime extension metadata is absent', async () => {
    const metadata = context.extensionAbilityInfo;
    delete context.extensionAbilityInfo;
    try {
        keyboardService.selectLanguage('en');
        await settle();
        assert.equal(switches[0].name, 'io.github.veynamer.heliboard');
        assert.equal(switches[0].id, 'heliboard_en');
    } finally {
        context.extensionAbilityInfo = metadata;
    }
});

test('returning to an editor applies options changed in the standalone settings', async () => {
    settingsStore.options.numberRow = true;
    settingsStore.options.showHints = false;
    settingsStore.language = 'en';
    listeners.get('inputStart')({ hide: async () => {} }, { getEditorAttribute: async () => ({ inputPattern: -1, enterKeyType: 2 }) });
    await settle();
    assert.equal(reloads, 1);
    assert.equal(keyboardService.model.numberRow, true);
    assert.equal(keyboardService.model.language, 'en');
    assert.equal(keyboardService.model.showHints, false);
    assert.equal(keyboardService.model.rows()[0].map(key => key.value).join(''), '1234567890');
});

test('runtime option updates do not publish or resize before settings are persisted', async () => {
    let release;
    const blocked = new Promise(resolve => { release = resolve; });
    beforeSave = () => blocked;
    const options = new KeyboardOptions();
    options.numberRow = true;
    keyboardService.updateOptions(options);
    await settle();
    assert.equal(keyboardService.model.numberRow, false);
    release();
    await settle();
    assert.equal(keyboardService.model.numberRow, true);
});

test('a failed runtime settings write leaves the current layout unchanged', async () => {
    rejectSave = true;
    const options = new KeyboardOptions();
    options.numberRow = true;
    keyboardService.updateOptions(options);
    await settle();
    assert.equal(keyboardService.model.numberRow, false);
    assert.equal(storage.get('keyboardError'), 'error_input');
});
