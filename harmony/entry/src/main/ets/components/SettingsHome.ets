import { KeyboardOptions } from '../core/KeyboardOptions';
import { SETTINGS_CATEGORIES, SettingsCategory, SettingDefinition, searchSettings, searchLanguageSettings,
    categoryTitle } from '../settings/SettingsCatalog';
import { PAGE_TITLE_INSET } from './NativeDesign';
import { KeyIcon } from './KeyIcon';
import { SettingControl } from './SettingControl';
import { SettingsNotice } from './SettingsNotice';

@Component
export struct SettingsHome {
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop bottomInset: number = 0;
    @Prop ready: boolean = false;
    @Prop busy: boolean = false;
    @Prop message: ResourceStr = '';
    @Prop loadFailed: boolean = false;
    @Prop languageLabel: string = '';
    @State query: string = '';
    scroller: Scroller = new Scroller();
    onNavigate: (route: string) => void = () => {};
    onChange: (id: string, value: number) => void = () => {};
    onRetry: () => void = () => {};

    private text(key: string): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringByNameSync(key);
    }

    private matches(): SettingDefinition[] {
        return searchSettings(this.query, (key: string) => this.text(key));
    }

    private languageMatch(): boolean {
        return searchLanguageSettings(this.query, (key: string) => this.text(key));
    }

    @Builder
    category(category: SettingsCategory) {
        ListItem({ style: ListItemStyle.CARD }) {
            Row({ space: 16 }) {
                Stack() {
                    KeyIcon({ name: category.icon, iconSize: 24, tint: $r('sys.color.ohos_id_color_emphasize') })
                }.width(40).height(40).accessibilityLevel('no')
                Column({ space: 4 }) {
                    Text(this.text(category.title)).fontSize(16)
                        .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                    if (category.route === 'languages') {
                        Text(this.languageLabel).fontSize(14)
                            .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                    }
                }.layoutWeight(1)
                KeyIcon({ name: 'right', iconSize: 16, tint: $r('sys.color.ohos_id_color_text_secondary') })
                    .accessibilityLevel('no')
            }.padding(16).width('100%').constraintSize({ minHeight: 72 })
        }.height(undefined).enabled(this.ready).accessibilityGroup(true)
            .onClick(() => this.onNavigate(category.route))
    }

    build() {
        List({ space: 12, scroller: this.scroller }) {
            ListItem() {
                Search({ value: this.query, placeholder: $r('app.string.search_settings') })
                    .onChange((query: string) => { this.query = query; })
                    .accessibilityText($r('app.string.search_settings')).width('100%')
            }.padding({ left: 16, right: 16 }).selectable(false)
            if (this.message !== '') {
                ListItem({ style: ListItemStyle.CARD }) {
                    SettingsNotice({ message: this.message, retry: this.loadFailed, onRetry: () => this.onRetry() })
                }.height(undefined)
            }
            if (!this.ready && !this.loadFailed) {
                ListItem() {
                    LoadingProgress().width(32).height(32).accessibilityText($r('app.string.loading'))
                }.padding(16)
            }
            if (this.query.trim().length === 0) {
                ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                    ForEach(SETTINGS_CATEGORIES, (category: SettingsCategory) => {
                        this.category(category)
                    }, (category: SettingsCategory) => category.route)
                }
            } else {
                if (this.matches().length > 0) {
                    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                        ForEach(this.matches(), (definition: SettingDefinition) => {
                            ListItem({ style: ListItemStyle.CARD }) {
                                SettingControl({ definition: definition, options: this.options,
                                    interactive: this.ready && !this.busy, showCategory: true,
                                    category: this.text(categoryTitle(definition.route)),
                                    onChange: (id: string, value: number) => this.onChange(id, value) })
                            }.height(undefined)
                        }, (definition: SettingDefinition) => definition.id)
                    }
                } else if (!this.languageMatch()) {
                    ListItem() {
                        Text($r('app.string.no_settings_found')).fontSize(16)
                            .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%').textAlign(TextAlign.Center)
                    }.padding(24)
                }
                if (this.languageMatch()) {
                    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                        ForEach(SETTINGS_CATEGORIES.filter((category: SettingsCategory) => category.route === 'languages'),
                            (category: SettingsCategory) => {
                            this.category(category)
                        }, (category: SettingsCategory) => category.route)
                    }
                }
            }
        }.width('100%').height('100%').contentStartOffset(PAGE_TITLE_INSET + 8)
            .contentEndOffset(this.bottomInset + 16).scrollBar(BarState.Auto)
    }
}
