import { common } from '@kit.AbilityKit';
import { i18n } from '@kit.LocalizationKit';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { INTERFACE_LANGUAGES, InterfaceLanguage } from '../core/InterfaceLanguages';
import { settingsStore } from '../settings/SettingsStore';

@Component
export struct SettingsPanel {
    @Prop bottomInset: number = 0;
    @State options: KeyboardOptions = new KeyboardOptions();
    @State ready: boolean = false;
    @State message: ResourceStr = '';
    @State interfaceLanguage: string = 'default';
    @State keyboardLanguage: string = 'ru';
    private paths: NavPathStack = new NavPathStack();

    aboutToAppear(): void {
        settingsStore.reload(this.getUIContext().getHostContext() as common.UIAbilityContext).then(() => {
            this.options = settingsStore.options.copy();
            this.interfaceLanguage = settingsStore.interfaceLanguage;
            this.keyboardLanguage = settingsStore.language;
            this.ready = true;
        }).catch(() => { this.message = $r('app.string.error_load_settings'); });
    }

    private save(options: KeyboardOptions): void {
        this.options = options.normalized();
        settingsStore.save(this.options).catch(() => { this.message = $r('app.string.error_save_settings'); });
    }

    private text(resource: Resource): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringSync(resource.id);
    }

    private changeInterfaceLanguage(index: number): void {
        const language = INTERFACE_LANGUAGES[index]?.id;
        if (language === undefined) {
            return;
        }
        try {
            i18n.System.setAppPreferredLanguage(language);
            this.interfaceLanguage = language;
            settingsStore.saveInterfaceLanguage(language).catch(() => {
                this.message = $r('app.string.error_save_settings');
            });
            this.message = $r('app.string.restart_for_language');
        } catch {
            this.message = $r('app.string.error_language');
        }
    }

    private interfaceOptions(): SelectOption[] {
        return INTERFACE_LANGUAGES.map((language: InterfaceLanguage) => {
            const option: SelectOption = { value: language.id === 'default' ?
                this.text($r('app.string.system_default')) : language.name };
            return option;
        });
    }

    private interfaceLabel(): string {
        const language = INTERFACE_LANGUAGES.find((item: InterfaceLanguage) => item.id === this.interfaceLanguage);
        return language === undefined || language.id === 'default' ?
            this.text($r('app.string.system_default')) : language.name;
    }

    private selectKeyboardLanguage(language: string): void {
        this.keyboardLanguage = language;
        settingsStore.saveLanguage(language).catch(() => { this.message = $r('app.string.error_save_settings'); });
    }

    @Builder
    sectionTitle(title: Resource) {
        Text(title).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .width('100%').padding({ left: 16, top: 16, bottom: 8 })
    }

    @Builder
    category(title: Resource, route: string) {
        ListItem({ style: ListItemStyle.CARD }) {
            Row({ space: 12 }) {
                Text(title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
                Text('›').fontSize(24).fontColor($r('sys.color.ohos_id_color_text_secondary')).accessibilityLevel('no')
            }.width('100%').padding({ left: 16, right: 16, top: 18, bottom: 18 })
        }.height(undefined).onClick(() => this.paths.pushPathByName(route, null))
            .accessibilityText(title).accessibilityLevel('yes')
    }

    @Builder
    setting(title: Resource, value: boolean, change: (value: boolean) => void) {
        ListItem({ style: ListItemStyle.CARD }) {
            Row({ space: 16 }) {
                Text(title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: value }).onChange(change).accessibilityText(title)
            }.padding({ left: 16, right: 16, top: 14, bottom: 14 }).width('100%')
        }.height(undefined)
    }

    @Builder
    slider(title: Resource, label: Resource, value: number, minimum: number, maximum: number,
        step: number, change: (value: number) => void) {
        ListItem({ style: ListItemStyle.CARD }) {
            Column({ space: 12 }) {
                Row({ space: 12 }) {
                    Text(title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
                    Text(label).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                }.width('100%')
                Slider({ value: value, min: minimum, max: maximum, step: step }).accessibilityText(title)
                    .onChange((next: number, mode: SliderChangeMode) => {
                        if (mode === SliderChangeMode.End) {
                            change(next);
                        }
                    })
            }.padding({ left: 16, right: 16, top: 16, bottom: 8 }).width('100%')
        }.height(undefined)
    }

    @Builder
    languages() {
        List({ space: 12 }) {
            ListItemGroup({ header: this.sectionTitle($r('app.string.keyboard_languages')), style: ListItemGroupStyle.CARD }) {
                ListItem({ style: ListItemStyle.CARD }) {
                    Row({ space: 12 }) {
                        Column({ space: 6 }) {
                            Text($r('app.string.language_russian')).fontSize(16)
                                .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                            Text('ЙЦУКЕН').fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                        }.layoutWeight(1)
                        Radio({ value: 'ru', group: 'keyboardLanguage' }).checked(this.keyboardLanguage === 'ru')
                            .accessibilityText($r('app.string.language_russian'))
                            .onChange((selected: boolean) => { if (selected) { this.selectKeyboardLanguage('ru'); } })
                    }.padding(16).width('100%')
                }.height(undefined)
                ListItem({ style: ListItemStyle.CARD }) {
                    Row({ space: 12 }) {
                        Column({ space: 6 }) {
                            Text($r('app.string.language_english')).fontSize(16)
                                .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                            Text('QWERTY').fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                        }.layoutWeight(1)
                        Radio({ value: 'en', group: 'keyboardLanguage' }).checked(this.keyboardLanguage === 'en')
                            .accessibilityText($r('app.string.language_english'))
                            .onChange((selected: boolean) => { if (selected) { this.selectKeyboardLanguage('en'); } })
                    }.padding(16).width('100%')
                }.height(undefined)
            }
            ListItemGroup({ header: this.sectionTitle($r('app.string.interface_language')), style: ListItemGroupStyle.CARD }) {
                ListItem({ style: ListItemStyle.CARD }) {
                    Select(this.interfaceOptions())
                        .selected(Math.max(0, INTERFACE_LANGUAGES.findIndex((item: InterfaceLanguage) =>
                            item.id === this.interfaceLanguage)))
                        .value(this.interfaceLabel())
                        .onSelect((index: number) => this.changeInterfaceLanguage(index))
                        .accessibilityText($r('app.string.interface_language')).width('100%').padding(12)
                }.height(undefined)
            }
        }.width('100%').height('100%').contentEndOffset(this.bottomInset).scrollBar(BarState.Auto)
    }

    @Builder
    preferences() {
        List({ space: 12 }) {
            ListItemGroup({ header: this.sectionTitle($r('app.string.input')), style: ListItemGroupStyle.CARD }) {
                this.setting($r('app.string.show_hints'), this.options.showHints, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.showHints = enabled;
                    this.save(options);
                })
                this.setting($r('app.string.key_preview'), this.options.keyPreview, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.keyPreview = enabled;
                    this.save(options);
                })
            }
            ListItemGroup({ header: this.sectionTitle($r('app.string.additional_keys')), style: ListItemGroupStyle.CARD }) {
                this.setting($r('app.string.number_row'), this.options.numberRow, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.numberRow = enabled;
                    this.save(options);
                })
            }
            ListItemGroup({ header: this.sectionTitle($r('app.string.gestures')), style: ListItemGroupStyle.CARD }) {
                this.setting($r('app.string.space_swipe'), this.options.spaceSwipe, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.spaceSwipe = enabled;
                    this.save(options);
                })
            }
        }.width('100%').height('100%').contentEndOffset(this.bottomInset).scrollBar(BarState.Auto)
    }

    @Builder
    appearance() {
        List({ space: 12 }) {
            ListItemGroup({ header: this.sectionTitle($r('app.string.keyboard_size')), style: ListItemGroupStyle.CARD }) {
                this.slider($r('app.string.keyboard_height'), $r('app.string.percent', Math.round(this.options.height * 100)),
                    this.options.height * 100, 85, 125, 5, (value: number) => {
                        const options = this.options.copy();
                        options.height = value / 100;
                        this.save(options);
                    })
                this.slider($r('app.string.font_size'), $r('app.string.percent', Math.round(this.options.fontScale * 100)),
                    this.options.fontScale * 100, 85, 120, 5, (value: number) => {
                        const options = this.options.copy();
                        options.fontScale = value / 100;
                        this.save(options);
                    })
            }
            ListItemGroup({ header: this.sectionTitle($r('app.string.key_feedback')), style: ListItemGroupStyle.CARD }) {
                this.setting($r('app.string.key_animations'), this.options.animations, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.animations = enabled;
                    this.save(options);
                })
            }
        }.width('100%').height('100%').contentEndOffset(this.bottomInset).scrollBar(BarState.Auto)
    }

    @Builder
    advanced() {
        List({ space: 12 }) {
            ListItemGroup({ header: this.sectionTitle($r('app.string.keypress')), style: ListItemGroupStyle.CARD }) {
                this.slider($r('app.string.long_press_delay'), $r('app.string.milliseconds', this.options.longPressDelay),
                    this.options.longPressDelay, 200, 1000, 50, (value: number) => {
                        const options = this.options.copy();
                        options.longPressDelay = value;
                        this.save(options);
                    })
            }
            ListItem({ style: ListItemStyle.CARD }) {
                Button($r('app.string.reset_settings')).width('100%').backgroundColor(Color.Transparent)
                    .onClick(() => {
                        this.getUIContext().showAlertDialog({
                            title: $r('app.string.reset_settings'), message: $r('app.string.reset_confirmation'),
                            primaryButton: { value: $r('app.string.cancel'), action: () => {} },
                            secondaryButton: { value: $r('app.string.reset'), action: () => this.save(new KeyboardOptions()) }
                        });
                    }).padding(8)
            }.height(undefined)
        }.width('100%').height('100%').contentEndOffset(this.bottomInset).scrollBar(BarState.Auto)
    }

    @Builder
    destination(name: string) {
        NavDestination() {
            if (name === 'languages') {
                this.languages()
            } else if (name === 'preferences') {
                this.preferences()
            } else if (name === 'appearance') {
                this.appearance()
            } else if (name === 'advanced') {
                this.advanced()
            }
        }.title(name === 'languages' ? $r('app.string.languages_layouts') :
            name === 'preferences' ? $r('app.string.preferences') :
            name === 'appearance' ? $r('app.string.appearance') : $r('app.string.advanced'))
            .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }

    build() {
        Column() {
            if (this.message !== '') {
                Text(this.message).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                    .padding(16).width('100%')
            }
            Navigation(this.paths) {
                List({ space: 12 }) {
                    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                        this.category($r('app.string.languages_layouts'), 'languages')
                        this.category($r('app.string.preferences'), 'preferences')
                        this.category($r('app.string.appearance'), 'appearance')
                        this.category($r('app.string.advanced'), 'advanced')
                    }
                }.width('100%').height('100%').contentEndOffset(this.bottomInset).scrollBar(BarState.Auto)
                    .enabled(this.ready)
            }.title($r('app.string.settings')).titleMode(NavigationTitleMode.Mini).mode(NavigationMode.Stack)
                .hideBackButton(true).navDestination(this.destination).width('100%').layoutWeight(1)
                .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
        }.width('100%').height('100%').backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
