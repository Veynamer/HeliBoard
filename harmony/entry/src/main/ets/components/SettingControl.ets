import { KeyboardOptions } from '../core/KeyboardOptions';
import { SettingDefinition, SETTINGS_CATALOG, settingValue } from '../settings/SettingsCatalog';

@Component
export struct SettingControl {
    @Prop definition: SettingDefinition = SETTINGS_CATALOG[0];
    @Prop @Watch('syncValue') options: KeyboardOptions = new KeyboardOptions();
    @Prop interactive: boolean = true;
    @Prop showCategory: boolean = false;
    @Prop category: string = '';
    @State sliderValue: number = 0;
    onChange: (id: string, value: number) => void = () => {};

    aboutToAppear(): void {
        this.syncValue();
    }

    private syncValue(): void {
        this.sliderValue = settingValue(this.options, this.definition.id);
    }

    private title(): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringByNameSync(this.definition.title);
    }

    @Builder
    label() {
        Column({ space: 4 }) {
            if (this.showCategory) {
                Text(this.category).fontSize(12).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
            }
            Text(this.title()).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
        }.layoutWeight(1)
    }

    build() {
        Column({ space: 12 }) {
            Row({ space: 16 }) {
                this.label()
                if (this.definition.kind === 'toggle') {
                    Toggle({ type: ToggleType.Switch, isOn: settingValue(this.options, this.definition.id) === 1 })
                        .accessibilityText(this.title()).enabled(this.interactive)
                        .onChange((enabled: boolean) => this.onChange(this.definition.id, Number(enabled)))
                } else {
                    Text(this.definition.id === 'longPressDelay' ?
                        $r('app.string.milliseconds', Math.round(this.sliderValue)) :
                        $r('app.string.percent', Math.round(this.sliderValue)))
                        .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).flexShrink(0)
                }
            }.width('100%').constraintSize({ minHeight: 32 })
            if (this.definition.kind === 'slider') {
                Slider({ value: this.sliderValue, min: this.definition.minimum, max: this.definition.maximum,
                    step: this.definition.step }).width('100%').accessibilityText(this.title()).enabled(this.interactive)
                    .onChange((value: number, mode: SliderChangeMode) => {
                        this.sliderValue = value;
                        if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                            this.onChange(this.definition.id, value);
                        }
                    })
            }
        }.padding(16).width('100%')
    }
}
