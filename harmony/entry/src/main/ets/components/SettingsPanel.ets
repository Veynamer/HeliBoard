import { KeyboardOptions } from '../core/KeyboardOptions';

@Component
export struct SettingsPanel {
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop bottomInset: number = 0;
    onChange: (options: KeyboardOptions) => void = () => {};

    @Builder
    sectionTitle(title: string) {
        Text(title).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .width('100%').padding({ left: 16, top: 16, bottom: 8 })
    }

    @Builder
    setting(title: string, subtitle: string, value: boolean, change: (value: boolean) => void) {
        ListItem({ style: ListItemStyle.CARD }) {
            Row({ space: 16 }) {
                Column({ space: 4 }) {
                    Text(title).fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                    Text(subtitle).fontSize(12).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                }.layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: value }).onChange(change).accessibilityText(title)
            }.padding({ left: 12, right: 12, top: 16, bottom: 16 }).width('100%')
        }.height(undefined)
    }

    build() {
        List({ space: 12 }) {
            ListItemGroup({ header: this.sectionTitle('Ввод'), style: ListItemGroupStyle.CARD }) {
                this.setting('Цифровой ряд', 'Отдельные клавиши от 1 до 0', this.options.numberRow, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.numberRow = enabled;
                    this.onChange(options);
                })
            }
            ListItemGroup({ header: this.sectionTitle('Отклик клавиш'), style: ListItemGroupStyle.CARD }) {
                this.setting('Предпросмотр букв', 'Скрыт при вводе пароля', this.options.keyPreview, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.keyPreview = enabled;
                    this.onChange(options);
                })
                this.setting('Анимации нажатий', 'Подсветка и плавный отклик', this.options.animations, (enabled: boolean) => {
                    const options = this.options.copy();
                    options.animations = enabled;
                    this.onChange(options);
                })
            }
            ListItemGroup({ header: this.sectionTitle('Размер'), style: ListItemGroupStyle.CARD }) {
                ListItem({ style: ListItemStyle.CARD }) {
                    Column({ space: 12 }) {
                        Row() {
                            Text('Высота клавиатуры').fontSize(16)
                                .fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
                            Text(Math.round(this.options.height * 100) + '%').fontSize(14)
                                .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                        }.width('100%')
                        Slider({ value: this.options.height * 100, min: 85, max: 125, step: 5 })
                            .accessibilityText('Высота клавиатуры')
                            .onChange((value: number, mode: SliderChangeMode) => {
                                if (mode === SliderChangeMode.End) {
                                    const options = this.options.copy();
                                    options.height = value / 100;
                                    this.onChange(options);
                                }
                            })
                    }.padding({ left: 12, right: 12, top: 16, bottom: 8 }).width('100%')
                }.height(undefined)
            }
            ListItem() {
                Text('Настройки используют системные компоненты HarmonyOS. Тема автоматически следует за системой.')
                    .fontSize(12).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                    .padding({ left: 28, right: 28, bottom: 24 }).width('100%')
            }
        }.width('100%').height('100%').scrollBar(BarState.Auto).contentEndOffset(this.bottomInset)
            .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
