import { INTERFACE_LANGUAGES, InterfaceLanguage } from '../core/InterfaceLanguages';

@Component
export struct LanguageSettings {
    @Prop keyboardLanguage: string = 'ru';
    @Prop interfaceLanguage: string = 'default';
    @Prop interactive: boolean = true;
    onKeyboardLanguage: (language: string) => void = () => {};
    onInterfaceLanguage: (language: string) => void = () => {};

    private text(resource: Resource): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringSync(resource.id);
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

    @Builder
    languageRow(language: string, title: Resource, layout: string) {
        Row({ space: 16 }) {
            Column({ space: 4 }) {
                Text(title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                Text(layout).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
            }.layoutWeight(1)
            Radio({ value: language, group: 'keyboardLanguage' }).checked(this.keyboardLanguage === language)
                .accessibilityText(title).enabled(this.interactive)
                .onChange((selected: boolean) => { if (selected) { this.onKeyboardLanguage(language); } })
        }.width('100%').padding(16).constraintSize({ minHeight: 72 }).enabled(this.interactive)
            .onClick(() => this.onKeyboardLanguage(language))
    }

    build() {
        Column({ space: 0 }) {
            this.languageRow('ru', $r('app.string.language_russian'), 'ЙЦУКЕН')
            Divider().margin({ left: 16, right: 16 }).color($r('sys.color.ohos_id_color_list_separator'))
            this.languageRow('en', $r('app.string.language_english'), 'QWERTY')
            Divider().margin({ left: 16, right: 16 }).color($r('sys.color.ohos_id_color_list_separator'))
            Column({ space: 8 }) {
                Text($r('app.string.interface_language')).fontSize(16)
                    .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                Select(this.interfaceOptions()).width('100%').enabled(this.interactive)
                    .selected(Math.max(0, INTERFACE_LANGUAGES.findIndex((item: InterfaceLanguage) =>
                        item.id === this.interfaceLanguage))).value(this.interfaceLabel())
                    .onSelect((index: number) => {
                        const language = INTERFACE_LANGUAGES[index]?.id;
                        if (language !== undefined) { this.onInterfaceLanguage(language); }
                    }).accessibilityText($r('app.string.interface_language'))
            }.padding(16).width('100%')
        }.width('100%')
    }
}
