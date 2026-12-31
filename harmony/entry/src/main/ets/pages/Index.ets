import { common } from '@kit.AbilityKit';
import { CommonModifier } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { settingsStore } from '../settings/SettingsStore';
import { SettingsPanel } from '../components/SettingsPanel';

@Entry
@Component
struct Index {
    @State options: KeyboardOptions = new KeyboardOptions();
    @State ready: boolean = false;
    @State status: string = '';
    @State selectedTab: number = 0;
    private tabBarModifier: CommonModifier | undefined = this.createTabBarModifier();

    aboutToAppear(): void {
        settingsStore.open(this.getUIContext().getHostContext() as common.UIAbilityContext).then(() => {
            this.options = settingsStore.options.copy();
            this.ready = true;
        }).catch(() => { this.status = 'Не удалось загрузить настройки'; });
    }

    private save(options: KeyboardOptions): void {
        this.options = options;
        settingsStore.save(options).catch(() => { this.status = 'Не удалось сохранить настройки'; });
    }

    private createTabBarModifier(): CommonModifier | undefined {
        if (deviceInfo.sdkApiVersion < 15) {
            return undefined;
        }
        return new CommonModifier().borderRadius(32).clip(true)
            .constraintSize({ minWidth: 260, maxWidth: 340 }).margin({ bottom: 16 })
            .backgroundEffect({ radius: 24, saturation: 1.1, brightness: 1,
                color: $r('app.color.navigation_glass') })
            .border({ width: 0.75, color: $r('app.color.navigation_outline') })
            .shadow({ radius: 14, color: $r('app.color.navigation_shadow'), offsetY: 3 });
    }

    private tabStyle(icon: Resource, label: string): BottomTabBarStyle {
        return BottomTabBarStyle.of(icon, label).layoutMode(LayoutMode.VERTICAL).padding(8)
            .labelStyle({ font: { size: 11 }, selectedColor: $r('sys.color.ohos_id_color_emphasize'),
                unselectedColor: $r('sys.color.ohos_id_color_text_secondary') })
            .iconStyle({ selectedColor: $r('sys.color.ohos_id_color_emphasize'),
                unselectedColor: $r('sys.color.ohos_id_color_text_secondary') });
    }

    @Builder
    sectionTitle(title: string) {
        Text(title).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .width('100%').padding({ left: 16, top: 16, bottom: 8 })
    }

    @Builder
    testField(placeholder: string, type: InputType, enter: EnterKeyType) {
        ListItem({ style: ListItemStyle.CARD }) {
            TextInput({ placeholder: placeholder }).type(type).enterKeyType(enter)
                .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                .height(52).margin({ top: 4, bottom: 4 })
        }.height(undefined)
    }

    build() {
        Navigation() {
            Column() {
                if (this.status.length > 0) {
                    Text(this.status).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                        .padding(12).width('100%')
                }
                Tabs({ barPosition: BarPosition.End, index: $$this.selectedTab, barModifier: this.tabBarModifier }) {
                    TabContent() {
                        SettingsPanel({ options: this.options, bottomInset: 96,
                            onChange: (options: KeyboardOptions) => this.save(options) })
                            .enabled(this.ready)
                    }.tabBar(this.tabStyle($r('app.media.ic_settings'), 'Настройки'))
                    TabContent() {
                        List({ space: 12 }) {
                            ListItemGroup({ header: this.sectionTitle('Проверка ввода'), style: ListItemGroupStyle.CARD }) {
                                this.testField('Напишите что-нибудь…', InputType.Normal, EnterKeyType.Next)
                                this.testField('Поиск', InputType.Normal, EnterKeyType.Search)
                                this.testField('Номер телефона', InputType.PhoneNumber, EnterKeyType.Next)
                                this.testField('Пароль', InputType.Password, EnterKeyType.Done)
                                ListItem({ style: ListItemStyle.CARD }) {
                                    TextArea({ placeholder: 'Несколько строк текста' }).height(112)
                                        .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                                        .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                                        .margin({ top: 4, bottom: 4 })
                                }.height(undefined)
                            }
                            ListItemGroup({ header: this.sectionTitle('Жесты'), style: ListItemGroupStyle.CARD }) {
                                ListItem({ style: ListItemStyle.CARD }) {
                                    Text('Удерживайте букву для вариантов. Дважды нажмите Shift для Caps Lock. ' +
                                        'Проведите по пробелу для перемещения курсора. Emoji и язык — снизу, ' +
                                        'редактирование и знаки препинания — в меню ⋯.')
                                        .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_primary'))
                                        .padding(16).width('100%')
                                }.height(undefined)
                            }
                        }.width('100%').height('100%').scrollBar(BarState.Auto).contentEndOffset(96)
                    }.tabBar(this.tabStyle($r('app.media.ic_keyboard'), 'Проверка'))
                    TabContent() {
                        List({ space: 12 }) {
                            ListItemGroup({ header: this.sectionTitle('Подключение'), style: ListItemGroupStyle.CARD }) {
                                ListItem({ style: ListItemStyle.CARD }) {
                                    Column({ space: 8 }) {
                                        Text('Выберите HeliBoard в настройках ввода').fontSize(16)
                                            .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                                        Text('Система и обновления → Язык и ввод → Клавиатура по умолчанию. ' +
                                            'В Droidmony откройте настройки HarmonyOS внутри контейнера.')
                                            .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                                    }.padding(16).width('100%')
                                }.height(undefined)
                            }
                            ListItemGroup({ header: this.sectionTitle('О приложении'), style: ListItemGroupStyle.CARD }) {
                                ListItem({ style: ListItemStyle.CARD }) {
                                    Column({ space: 10 }) {
                                        Text('HeliBoard Harmony 0.3.3').fontSize(16)
                                            .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                                        Text('Русский · English · GPL v3').fontSize(14)
                                            .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                                        Text('Работает офлайн. Ввод и история буфера не сохраняются. ' +
                                            'Словари, автокоррекция и свайп пока не перенесены.')
                                            .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                                    }.padding(16).width('100%')
                                }.height(undefined)
                            }
                        }.width('100%').height('100%').scrollBar(BarState.Auto).contentEndOffset(96)
                    }.tabBar(this.tabStyle($r('app.media.ic_info'), 'Справка'))
                }.barMode(BarMode.Fixed).barWidth('78%').barHeight(64).barOverlap(true)
                    .barBackgroundColor(Color.Transparent)
                    .barBackgroundBlurStyle(deviceInfo.sdkApiVersion >= 15 ? BlurStyle.NONE : BlurStyle.COMPONENT_THIN)
                    .animationDuration(180).width('100%').layoutWeight(1)
                    .onChange((index: number) => { this.selectedTab = index; })
                    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
            }.width('100%').height('100%')
        }
        .title('HeliBoard').titleMode(NavigationTitleMode.Mini).mode(NavigationMode.Stack).hideBackButton(true)
        .backgroundColor($r('sys.color.ohos_id_color_sub_background')).width('100%').height('100%')
    }
}
