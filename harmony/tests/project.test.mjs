import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { test } from 'node:test';

const readJson = async path => JSON.parse(await readFile(new URL('../' + path, import.meta.url), 'utf8'));

test('floating navigation uses UIDesign Kit on supported systems and keeps the native ArkUI fallback', async () => {
    const source = await readFile(new URL('../entry/src/main/ets/pages/Index.ets', import.meta.url), 'utf8');
    const design = await readFile(new URL('../entry/src/main/ets/components/NativeDesign.ets', import.meta.url), 'utf8');
    assert.ok(source.includes('barPosition: BarPosition.End'));
    assert.ok(source.includes('BottomTabBarStyle.of('));
    assert.ok(source.includes("import { HdsTabs } from '@kit.UIDesignKit'"));
    assert.ok(source.includes('.barFloatingStyle('));
    assert.ok(source.includes('if (USE_HDS_FLOATING_TABS)'));
    assert.ok(design.includes('deviceInfo.sdkApiVersion >= 23'));
    assert.ok(design.includes("canIUse('SystemCapability.UIDesign.HDSComponent.Core')"));
    assert.ok(source.includes('.barOverlap(true)'));
    assert.ok(source.includes('index: $$this.selectedTab'));
    assert.ok(source.includes('new CommonModifier().borderRadius(32).clip(true)'));
    assert.ok(source.includes('.barBackgroundBlurStyle(BlurStyle.COMPONENT_THIN)'));
    assert.ok(source.includes(".barBackgroundColor($r('app.color.navigation_glass'))"));
    assert.ok(!source.includes('.backgroundEffect('));
    assert.ok(source.includes('deviceInfo.sdkApiVersion < 15'));
    assert.ok(!source.includes('navigationItem('));
    assert.ok(!source.includes('TabsController'));
    assert.ok(source.includes('bottomInset: TAB_CONTENT_INSET'));
    for (const name of ['SettingsHome', 'SettingsForm', 'TypingTest', 'AboutPanel']) {
        const content = await readFile(new URL('../entry/src/main/ets/components/' + name + '.ets', import.meta.url), 'utf8');
        assert.ok(content.includes('.contentEndOffset('), name);
        assert.ok(content.includes('.contentStartOffset(PAGE_TITLE_INSET + 8)'), name);
    }
    assert.ok(source.includes('.margin({ bottom: 8 })'));
    for (const theme of ['base', 'dark']) {
        const { color } = await readJson('entry/src/main/resources/' + theme + '/element/navigation_colors.json');
        assert.deepEqual(color.map(entry => entry.name).sort(), ['navigation_glass', 'navigation_outline', 'navigation_shadow']);
    }
});

test('keyboard tools stay in the top row without duplicating the native bottom panel', async () => {
    for (const theme of ['base', 'dark']) {
        const { color } = await readJson('entry/src/main/resources/' + theme + '/element/ios_keyboard_colors.json');
        const colors = new Map(color.map(entry => [entry.name, entry.value]));
        assert.equal(colors.get('keyboard_action'), colors.get('keyboard_control'));
        assert.equal(colors.get('keyboard_on_action'), colors.get('keyboard_text'));
    }
    const source = await readFile(new URL('../entry/src/main/ets/pages/Keyboard.ets', import.meta.url), 'utf8');
    const toolsPosition = source.indexOf("KeyIcon({ name: 'more'");
    const rowsPosition = source.indexOf('KeyboardSurface({');
    assert.ok(toolsPosition >= 0 && toolsPosition < rowsPosition);
    assert.ok(source.indexOf('this.toolbarButton(this.mode') < rowsPosition);
    assert.ok(!source.includes("this.toolbarButton('globe'"));
    assert.ok(!source.includes('.height(36)'));
    assert.ok(!source.slice(rowsPosition).includes('.bindMenu(['));
    assert.ok(source.includes("keyboardService.selectLanguage('ru')"));
    assert.ok(source.includes("keyboardService.selectLanguage('en')"));
    assert.ok(source.includes('.bindMenu(['));
    assert.ok(source.includes('keyboardService.openSettings()'));
    assert.ok(source.includes("this.showMode('edit')"));
    assert.ok(source.includes("this.press('hide')"));
    assert.ok(!source.includes(".backgroundColor($r('app.color.keyboard_toolbar'))"));
});

test('HdsTabs uses an explicit index and change callback instead of the unsupported native two-way macro', async () => {
    const source = await readFile(new URL('../entry/src/main/ets/pages/Index.ets', import.meta.url), 'utf8');
    const start = source.indexOf('HdsTabs({');
    const end = source.indexOf('} else {', start);
    assert.ok(start >= 0 && end > start);
    const nativeTabs = source.slice(start, end);
    assert.ok(nativeTabs.includes('index: this.selectedTab'));
    assert.ok(nativeTabs.includes('.onChange((index: number) => { this.selectedTab = index; })'));
    assert.ok(!nativeTabs.includes('$$this'));
});

test('native card list items opt out of the default fixed height to fit their content', async () => {
    for (const path of ['components/SettingsHome.ets', 'components/SettingsForm.ets',
        'components/TypingTest.ets', 'components/AboutPanel.ets']) {
        const source = await readFile(new URL('../entry/src/main/ets/' + path, import.meta.url), 'utf8');
        const cards = source.split('ListItem({ style: ListItemStyle.CARD })').length - 1;
        assert.ok(cards > 0, path);
        assert.equal(source.split('}.height(undefined)').length - 1, cards, path);
    }
});

test('application and package versions remain in sync', async () => {
    const { app } = await readJson('AppScope/app.json5');
    const project = await readJson('oh-package.json5');
    const entry = await readJson('entry/oh-package.json5');
    assert.equal(app.versionName, project.version);
    assert.equal(app.versionName, entry.version);
});

test('keyboard themes stay separate from native Harmony settings', async () => {
    const light = await readJson('entry/src/main/resources/base/element/ios_keyboard_colors.json');
    const dark = await readJson('entry/src/main/resources/dark/element/ios_keyboard_colors.json');
    assert.deepEqual(light.color.map(color => color.name).sort(), dark.color.map(color => color.name).sort());
    for (const theme of [light, dark]) {
        assert.equal(new Set(theme.color.map(color => color.name)).size, theme.color.length);
        for (const color of theme.color) {
            assert.ok(color.name.startsWith('keyboard_'));
            assert.match(color.value, /^#[0-9A-F]{6}([0-9A-F]{2})?$/);
        }
    }
    const settings = await readFile(new URL('../entry/src/main/ets/components/SettingsForm.ets', import.meta.url), 'utf8');
    const control = await readFile(new URL('../entry/src/main/ets/components/SettingControl.ets', import.meta.url), 'utf8');
    assert.ok(settings.includes('ListItemGroupStyle.CARD'));
    assert.ok(settings.includes('ListItemStyle.CARD'));
    assert.ok(control.includes('ToggleType.Switch'));
    assert.ok(control.includes('Slider('));
    assert.ok(control.includes('sys.color.ohos_id_color_text_primary'));
    assert.ok(!settings.includes('app.color.keyboard_'));
    assert.ok(!control.includes('app.color.keyboard_'));
});

test('native navigation binds scroll effects to the actual page scrollers without scripted blur or titles', async () => {
    for (const component of ['NativePage', 'SettingsPanel']) {
        const source = await readFile(new URL('../entry/src/main/ets/components/' + component + '.ets', import.meta.url), 'utf8');
        assert.ok(source.includes('HdsNavigation'));
        assert.ok(source.includes('.bindToScrollable('));
        assert.ok(source.includes('NavigationTitleMode.Mini'));
        assert.ok(!source.includes('setInterval'));
        assert.ok(!source.includes('.onScroll('));
    }
    const source = await readFile(new URL('../entry/src/main/ets/components/NativeDesign.ets', import.meta.url), 'utf8');
    assert.ok(source.includes('ScrollEffectType.COMMON_BLUR'));
    assert.ok(source.includes('USE_HDS_NAVIGATION ? 56 : 0'));
});

test('keys have no blur layers and the shared surface creates only visible previews and popups', async () => {
    const key = await readFile(new URL('../entry/src/main/ets/components/KeyCap.ets', import.meta.url), 'utf8');
    const surface = await readFile(new URL('../entry/src/main/ets/components/KeyboardSurface.ets', import.meta.url), 'utf8');
    const page = await readFile(new URL('../entry/src/main/ets/pages/Keyboard.ets', import.meta.url), 'utf8');
    const preview = surface.slice(surface.indexOf('if (this.previewText.length > 0)'));
    assert.ok(preview.includes('TextAlign.Center'));
    assert.ok(preview.includes('backgroundBlurStyle(BlurStyle.COMPONENT_THIN)'));
    assert.equal(key.split('backgroundBlurStyle(').length - 1, 0);
    assert.equal(surface.split('backgroundBlurStyle(').length - 1, 2);
    assert.equal(page.split('backgroundBlurStyle(').length - 1, 1);
    assert.ok(surface.includes('Math.min(this.surfaceWidth - 52, frame.left + frame.width / 2 - 26)'));
    assert.ok(!key.includes('.scale('));
});

test('layout changes rebuild key visuals without recreating the touch surface on Shift', async () => {
    const source = await readFile(new URL('../entry/src/main/ets/pages/Keyboard.ets', import.meta.url), 'utf8');
    const surface = await readFile(new URL('../entry/src/main/ets/components/KeyboardSurface.ets', import.meta.url), 'utf8');
    assert.ok(source.includes('readRows: () => keyboardService.model.rows()'));
    assert.ok(source.includes("inputContext: this.session + ':' + this.language + ':' + this.layer"));
    assert.ok(surface.includes("frame.id + ':' + frame.key.value"));
    assert.ok(surface.includes("@Prop @Watch('updateLayout') layoutToken"));
    assert.ok(source.includes('this.layoutToken = keyboardService.model.viewToken()'));
    assert.ok(source.includes("@State language: string = 'ru'"));
    assert.ok(source.includes('this.language = keyboardService.model.language'));
    assert.ok(!source.includes('this.alternatives = held.alternatives'));
});

test('settings launch the standalone ability, never an embedded keyboard panel', async () => {
    const page = await readFile(new URL('../entry/src/main/ets/pages/Keyboard.ets', import.meta.url), 'utf8');
    const service = await readFile(new URL('../entry/src/main/ets/inputmethod/KeyboardService.ets', import.meta.url), 'utf8');
    const ability = await readFile(new URL('../entry/src/main/ets/entryability/EntryAbility.ets', import.meta.url), 'utf8');
    assert.ok(!page.includes('SettingsPanel'));
    assert.ok(!page.includes("this.showMode('settings')"));
    assert.ok(service.includes('context.startAbility({'));
    assert.ok(service.includes("abilityName: 'SettingsAbility'"));
    assert.ok(service.includes('await settingsStore.reload(this.context)'));
    assert.ok(ability.includes('onNewWant(want: Want)'));
    assert.ok(ability.includes("this.tabStorage.setOrCreate('settingsTab', 0)"));
    const index = await readFile(new URL('../entry/src/main/ets/pages/Index.ets', import.meta.url), 'utf8');
    assert.ok(index.includes("@LocalStorageLink('settingsTab')"));
    assert.ok(index.includes('@Entry({ useSharedStorage: true })'));
    assert.ok(!index.includes("@StorageLink('settingsTab')"));
    const settingsAbility = await readFile(new URL('../entry/src/main/ets/entryability/SettingsAbility.ets', import.meta.url), 'utf8');
    assert.ok(settingsAbility.includes("loadContent('pages/Settings')"));
    assert.ok(!settingsAbility.includes('pages/Index'));
    const settingsPage = await readFile(new URL('../entry/src/main/ets/pages/Settings.ets', import.meta.url), 'utf8');
    assert.ok(!settingsPage.includes('TextInput'));
    assert.ok(!settingsPage.includes('Tabs('));
    const { module } = await readJson('entry/src/main/module.json5');
    const settings = module.abilities.find(ability => ability.name === 'SettingsAbility');
    assert.equal(settings.launchType, 'singleton');
    assert.equal(settings.exported, false);
    assert.equal(module.abilities.filter(ability => ability.skills?.length).length, 1);
});

test('long-press letters use a local sliding popup and release commits the selected variant', async () => {
    const surface = await readFile(new URL('../entry/src/main/ets/components/KeyboardSurface.ets', import.meta.url), 'utf8');
    const controller = await readFile(new URL('../entry/src/main/ets/core/PointerController.ts', import.meta.url), 'utf8');
    assert.ok(surface.includes('ForEach(this.popupGeometry.cells'));
    assert.ok(surface.includes('.position({ x: this.popupLeft, y: this.popupTop })'));
    assert.ok(surface.includes('this.popupValues = []'));
    assert.ok(controller.includes('pointer.selected = variantIndex('));
    assert.ok(controller.includes('this.onKey(frame.key.alternatives[pointer.selected])'));
});

test('emoji category buttons give their text the full button area without shrinking', async () => {
    const source = await readFile(new URL('../entry/src/main/ets/components/EmojiPanel.ets', import.meta.url), 'utf8');
    assert.ok(source.includes('Text(category.icon)'));
    assert.ok(source.includes('.padding(0).flexShrink(0)'));
    assert.ok(!source.includes('Button(category.icon'));
});

test('one touch surface owns all pointer IDs and timers, independent of visual key lifetimes', async () => {
    const surface = await readFile(new URL('../entry/src/main/ets/components/KeyboardSurface.ets', import.meta.url), 'utf8');
    const key = await readFile(new URL('../entry/src/main/ets/components/KeyCap.ets', import.meta.url), 'utf8');
    assert.ok(surface.includes('event.changedTouches.forEach((point: TouchObject)'));
    assert.ok(surface.includes('this.controller.down(point.id, point.x, point.y'));
    assert.ok(surface.includes('this.controller.up(point.id, point.x, point.y'));
    assert.ok(surface.includes('this.controller.nextDeadline()'));
    assert.ok(surface.includes('this.controller.cancel()'));
    assert.ok(surface.includes('pressed: this.pressedIds.includes(frame.id)'));
    assert.ok(surface.includes('.zIndex(2).hitTestBehavior(HitTestMode.None)'));
    assert.ok(!key.includes('.onTouch('));
    assert.ok(!key.includes('setTimeout('));
    assert.ok(!key.includes('setInterval('));
});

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
    assert.deepEqual(subtypes.map(subtype => subtype.locale), ['ru-RU', 'en-US']);
    assert.equal(subtypes[0].id, 'heliboard_ru_en');
});

test('the build targets HarmonyOS and needs no signing secrets to produce an unsigned HAP', async () => {
    const { app } = await readJson('build-profile.json5');
    assert.equal(app.products[0].runtimeOS, 'HarmonyOS');
    assert.equal(app.products[0].signingConfig, undefined);
    assert.deepEqual(app.signingConfigs, []);
});
