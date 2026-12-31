import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { registerHooks, stripTypeScriptTypes } from 'node:module';
import { after, test } from 'node:test';

globalThis.LocalStorage = class {
    constructor(values = {}) { this.values = new Map(Object.entries(values)); }
    setOrCreate(key, value) { this.values.set(key, value); }
    get(key) { return this.values.get(key); }
};
const hook = registerHooks({
    resolve(specifier, context, nextResolve) {
        if (specifier === '@kit.AbilityKit') {
            return { url: 'data:text/javascript,export class UIAbility {}', shortCircuit: true };
        }
        return nextResolve(specifier, context);
    },
    load(url, context, nextLoad) {
        if (/\/entryability\/(EntryAbility|SettingsAbility)\.ets$/.test(url)) {
            return { format: 'module', source: stripTypeScriptTypes(readFileSync(new URL(url), 'utf8')), shortCircuit: true };
        }
        return nextLoad(url, context);
    }
});
const { default: EntryAbility } = await import('../entry/src/main/ets/entryability/EntryAbility.ets');
const { default: SettingsAbility } = await import('../entry/src/main/ets/entryability/SettingsAbility.ets');
after(() => { hook.deregister(); delete globalThis.LocalStorage; });

function open(ability) {
    const loads = [];
    ability.onWindowStageCreate({ loadContent: async (...argumentsList) => { loads.push(argumentsList); } });
    assert.equal(loads.length, 1);
    assert.equal(loads[0][0], 'pages/Index');
    return loads[0][1];
}

test('settings start on the native settings tab even when the entry ability is editing text', () => {
    const editor = open(new EntryAbility());
    editor.setOrCreate('settingsTab', 1);
    const settings = open(new SettingsAbility());
    assert.equal(settings.get('settingsTab'), 0);
    assert.equal(editor.get('settingsTab'), 1);
    assert.notEqual(editor, settings);
});

test('reopening an existing settings ability returns its own window to the settings tab', () => {
    const ability = new SettingsAbility();
    const storage = open(ability);
    storage.setOrCreate('settingsTab', 2);
    ability.onNewWant({});
    assert.equal(storage.get('settingsTab'), 0);
});

test('normal entry activation retains the test tab while the legacy settings route resets it', () => {
    const ability = new EntryAbility();
    const storage = open(ability);
    storage.setOrCreate('settingsTab', 1);
    ability.onNewWant({});
    assert.equal(storage.get('settingsTab'), 1);
    ability.onNewWant({ parameters: { 'heliboard.openSettings': true } });
    assert.equal(storage.get('settingsTab'), 0);
});
