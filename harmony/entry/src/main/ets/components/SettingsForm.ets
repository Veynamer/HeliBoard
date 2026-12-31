import { KeyboardOptions } from '../core/KeyboardOptions';
import { SETTINGS_CATALOG, SettingDefinition, settingSections } from '../settings/SettingsCatalog';
import { PAGE_TITLE_INSET } from './NativeDesign';
import { SettingControl } from './SettingControl';
import { SettingsNotice } from './SettingsNotice';
import { LanguageSettings } from './LanguageSettings';

@Component
export struct SettingsForm {
    @Prop route: string = 'preferences';
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop bottomInset: number = 0;
    @Prop interactive: boolean = true;
    @Prop message: ResourceStr = '';
    @Prop keyboardLanguage: string = 'ru';
    @Prop interfaceLanguage: string = 'default';
    scroller: Scroller = new Scroller();
    onChange: (id: string, value: number) => void = () => {};
    onReset: () => void = () => {};
    onKeyboardLanguage: (language: string) => void = () => {};
    onInterfaceLanguage: (language: string) => void = () => {};

    private text(key: string): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringByNameSync(key);
    }

    @Builder
    sectionHeader(section: string) {
        Text(this.text(section)).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 8 })
    }

    build() {
        List({ space: 12, scroller: this.scroller }) {
            if (this.message !== '') {
                ListItem({ style: ListItemStyle.CARD }) {
                    SettingsNotice({ message: this.message })
                }.height(undefined)
            }
            if (this.route === 'languages') {
                ListItemGroup({ header: this.sectionHeader('languages_layouts'), style: ListItemGroupStyle.CARD }) {
                    ListItem({ style: ListItemStyle.CARD }) {
                        LanguageSettings({ keyboardLanguage: this.keyboardLanguage, interfaceLanguage: this.interfaceLanguage,
                            interactive: this.interactive, onKeyboardLanguage: (language: string) => this.onKeyboardLanguage(language),
                            onInterfaceLanguage: (language: string) => this.onInterfaceLanguage(language) })
                    }.height(undefined)
                }
            } else {
                ForEach(settingSections(this.route), (section: string) => {
                    ListItemGroup({ header: this.sectionHeader(section), style: ListItemGroupStyle.CARD }) {
                        ForEach(SETTINGS_CATALOG.filter((definition: SettingDefinition) =>
                            definition.route === this.route && definition.section === section), (definition: SettingDefinition) => {
                            ListItem({ style: ListItemStyle.CARD }) {
                                SettingControl({ definition: definition, options: this.options, interactive: this.interactive,
                                    onChange: (id: string, value: number) => this.onChange(id, value) })
                            }.height(undefined)
                        }, (definition: SettingDefinition) => definition.id)
                    }
                }, (section: string) => section)
            }
            if (this.route === 'advanced') {
                ListItem({ style: ListItemStyle.CARD }) {
                    Button($r('app.string.reset_settings')).width('100%').backgroundColor(Color.Transparent)
                        .enabled(this.interactive).onClick(() => this.onReset()).padding(8).constraintSize({ minHeight: 56 })
                }.height(undefined)
            }
        }.width('100%').height('100%').contentStartOffset(PAGE_TITLE_INSET + 8)
            .contentEndOffset(this.bottomInset + 16).scrollBar(BarState.Auto)
    }
}
