import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { test } from 'node:test';

const readJson = async path => JSON.parse(await readFile(new URL('../' + path, import.meta.url), 'utf8'));

test('custom components do not redeclare the ArkUI members that broke compilation', async () => {
    const directory = new URL('../entry/src/main/ets/components/', import.meta.url);
    const files = (await readdir(directory)).filter(file => file.endsWith('.ets'));
    for (const file of files) {
        const source = await readFile(new URL(file, directory), 'utf8');
        assert.doesNotMatch(source, /^\s*(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:private|public|protected|readonly)\s+)*(?:key|size|background)\s*[:(]/m, file);
    }
});

test('project and Hvigor declare the same project model version', async () => {
    const project = await readJson('oh-package.json5');
    const hvigor = await readJson('hvigor/hvigor-config.json5');
    assert.equal(typeof project.modelVersion, 'string');
    assert.equal(project.modelVersion, hvigor.modelVersion);
});

test('the HAP registers a public input method, subtype and keyboard page without network permission', async () => {
    const { module } = await readJson('entry/src/main/module.json5');
    const extension = module.extensionAbilities.find(ability => ability.type === 'inputMethod');
    assert.equal(extension.exported, true);
    assert.equal(extension.metadata[0].resource, '$profile:input_method_config');
    assert.equal(module.requestPermissions, undefined);
    const { src } = await readJson('entry/src/main/resources/base/profile/main_pages.json');
    assert.ok(src.includes('pages/Keyboard'));
    const { subtypes } = await readJson('entry/src/main/resources/base/profile/input_method_config.json');
    assert.equal(subtypes.length, 1);
    assert.equal(subtypes[0].id, 'heliboard_ru_en');
});

test('the build targets HarmonyOS and needs no signing secrets to produce an unsigned HAP', async () => {
    const { app } = await readJson('build-profile.json5');
    assert.equal(app.products[0].runtimeOS, 'HarmonyOS');
    assert.equal(app.products[0].signingConfig, undefined);
    assert.deepEqual(app.signingConfigs, []);
});
