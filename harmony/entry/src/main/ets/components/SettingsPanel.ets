import { KeyboardOptions } from '../core/KeyboardOptions';

@Component
export struct SettingsPanel {
    @Prop options: KeyboardOptions = new KeyboardOptions();
    onChange: (options: KeyboardOptions) => void = () => {};

    @Builder
    setting(title: string, subtitle: string, value: boolean, change: (value: boolean) => void) {
        Row({ space: 16 }) {
            Column({ space: 4 }) {
                Text(title).fontSize(16).fontColor($r('app.color.text_primary')).width('100%')
                Text(subtitle).fontSize(12).fontColor($r('app.color.text_secondary')).width('100%')
            }.layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: value }).onChange(change)
        }.padding({ top: 12, bottom: 12 }).width('100%')
    }

    build() {
        Column() {
            this.setting('Цифровой ряд', 'Отдельные клавиши 1–0', this.options.numberRow, (enabled: boolean) => {
                const options = this.options.copy();
                options.numberRow = enabled;
                this.onChange(options);
            })
            Divider().color($r('app.color.divider'))
            this.setting('Предпросмотр букв', 'Не показывается в полях пароля', this.options.keyPreview, (enabled: boolean) => {
                const options = this.options.copy();
                options.keyPreview = enabled;
                this.onChange(options);
            })
            Divider().color($r('app.color.divider'))
            this.setting('Анимации нажатий', 'Мягкая подсветка и отклик клавиш', this.options.animations, (enabled: boolean) => {
                const options = this.options.copy();
                options.animations = enabled;
                this.onChange(options);
            })
            Divider().color($r('app.color.divider'))
            Row() {
                Text('Высота клавиатуры').fontSize(16).fontColor($r('app.color.text_primary')).layoutWeight(1)
                Text(Math.round(this.options.height * 100) + '%').fontSize(14).fontColor($r('app.color.text_secondary'))
            }.padding({ top: 14 })
            Slider({ value: this.options.height * 100, min: 85, max: 125, step: 5 })
                .onChange((value: number, mode: SliderChangeMode) => {
                    if (mode === SliderChangeMode.End) {
                        const options = this.options.copy();
                        options.height = value / 100;
                        this.onChange(options);
                    }
                })
        }.padding({ left: 16, right: 16 }).width('100%')
    }
}
