import { common } from '@kit.AbilityKit';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { settingsStore } from '../settings/SettingsStore';
import { SettingsPanel } from '../components/SettingsPanel';
import { KeyIcon } from '../components/KeyIcon';

@Entry
@Component
struct Index {
    @State options: KeyboardOptions = new KeyboardOptions();
    @State ready: boolean = false;
    @State status: string = '';

    aboutToAppear(): void {
        settingsStore.open(getContext(this) as common.UIAbilityContext).then(() => {
            this.options = settingsStore.options.copy();
            this.ready = true;
        }).catch(() => { this.status = 'Не удалось загрузить настройки'; });
    }

    private save(options: KeyboardOptions): void {
        this.options = options;
        settingsStore.save(options).catch(() => { this.status = 'Не удалось сохранить настройки'; });
    }

    @Builder
    sectionTitle(title: string) {
        Text(title).fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_secondary'))
            .width('100%').padding({ left: 14, top: 4 })
    }

    @Builder
    testField(placeholder: string, type: InputType, enter: EnterKeyType) {
        TextInput({ placeholder: placeholder }).type(type).enterKeyType(enter)
            .fontSize(16).fontColor($r('app.color.text_primary')).placeholderColor($r('app.color.text_secondary'))
            .backgroundColor($r('app.color.panel_background')).borderRadius(13).height(48)
    }

    build() {
        Navigation() {
            Scroll() {
                Column({ space: 12 }) {
                    Row({ space: 16 }) {
                        Stack() {
                            KeyIcon({ name: 'keyboard', iconSize: 32, tint: $r('app.color.on_accent') })
                        }.width(60).height(60).borderRadius(19).backgroundColor($r('app.color.accent'))
                        Column({ space: 5 }) {
                            Text('В вашем ритме').fontSize(22).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
                                .width('100%')
                            Text('Русский · English · офлайн').fontSize(14).fontColor($r('app.color.text_secondary')).width('100%')
                        }.layoutWeight(1)
                    }.padding(20).width('100%').borderRadius(24).backgroundColor($r('app.color.surface'))

                    this.sectionTitle('ПОДКЛЮЧЕНИЕ')
                    Column({ space: 10 }) {
                        Text('Выберите HeliBoard в настройках ввода').fontSize(17).fontWeight(FontWeight.Medium)
                            .fontColor($r('app.color.text_primary')).width('100%')
                        Text('Система и обновления → Язык и ввод → Клавиатура по умолчанию. ' +
                            'В Droidmony откройте настройки HarmonyOS внутри контейнера.')
                            .fontSize(14).fontColor($r('app.color.text_secondary')).width('100%')
                    }.padding(20).width('100%').borderRadius(24).backgroundColor($r('app.color.surface'))

                    this.sectionTitle('КЛАВИАТУРА')
                    SettingsPanel({ options: this.options, onChange: (options: KeyboardOptions) => this.save(options) })
                        .enabled(this.ready).borderRadius(24).backgroundColor($r('app.color.surface'))

                    this.sectionTitle('ПОПРОБУЙТЕ ЗДЕСЬ')
                    Column({ space: 10 }) {
                        this.testField('Напишите что-нибудь…', InputType.Normal, EnterKeyType.Next)
                        this.testField('Поиск', InputType.Normal, EnterKeyType.Search)
                        this.testField('Номер телефона', InputType.PhoneNumber, EnterKeyType.Next)
                        this.testField('Пароль', InputType.Password, EnterKeyType.Done)
                        TextArea({ placeholder: 'Несколько строк текста' }).height(100)
                            .fontSize(16).fontColor($r('app.color.text_primary')).placeholderColor($r('app.color.text_secondary'))
                            .backgroundColor($r('app.color.panel_background')).borderRadius(13)
                    }.padding(16).width('100%').borderRadius(24).backgroundColor($r('app.color.surface'))

                    this.sectionTitle('ЖЕСТЫ И ВОЗМОЖНОСТИ')
                    Column({ space: 10 }) {
                        Text('Удерживайте букву для вариантов. Дважды нажмите Shift для Caps Lock. ' +
                            'Проведите по пробелу, чтобы переместить курсор. Emoji и команды редактирования — над клавишами.')
                            .fontSize(14).fontColor($r('app.color.text_primary')).width('100%')
                        Text('Настройки и выбранный язык сохраняются. Содержимое полей и история буфера не сохраняются. ' +
                            'В полях пароля предпросмотр букв отключён.')
                            .fontSize(13).fontColor($r('app.color.text_secondary')).width('100%')
                        Text('HeliBoard Harmony 0.2.0 · GPL v3\nСловари, автокоррекция и свайп пока не перенесены.')
                            .fontSize(12).fontColor($r('app.color.text_secondary')).width('100%')
                    }.padding(20).width('100%').borderRadius(24).backgroundColor($r('app.color.surface'))
                    if (this.status.length > 0) {
                        Text(this.status).fontSize(14).fontColor($r('app.color.text_secondary'))
                    }
                }.padding({ left: 16, right: 16, top: 12, bottom: 28 }).width('100%')
            }.scrollBar(BarState.Off).width('100%').height('100%')
        }
        .title('HeliBoard').mode(NavigationMode.Stack).hideBackButton(true)
        .backgroundColor($r('app.color.page_background')).width('100%').height('100%')
    }
}
