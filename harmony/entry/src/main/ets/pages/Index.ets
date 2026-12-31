import { CommonModifier } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import { APP_VERSION } from '../core/AppInfo';
import { SettingsPanel } from '../components/SettingsPanel';

@Entry({ useSharedStorage: true })
@Component
struct Index {
    @LocalStorageLink('settingsTab') selectedTab: number = 0;
    private tabBarModifier: CommonModifier | undefined = this.createTabBarModifier();

    private createTabBarModifier(): CommonModifier | undefined {
        if (deviceInfo.sdkApiVersion < 15) {
            return undefined;
        }
        return new CommonModifier().borderRadius(32).clip(true)
            .constraintSize({ minWidth: 260, maxWidth: 340 }).margin({ bottom: 8 })
            .border({ width: 0.75, color: $r('app.color.navigation_outline') })
            .shadow({ radius: 14, color: $r('app.color.navigation_shadow'), offsetY: 3 });
    }

    private tabStyle(icon: Resource, label: Resource): BottomTabBarStyle {
        return BottomTabBarStyle.of(icon, label).layoutMode(LayoutMode.VERTICAL).padding(8)
            .labelStyle({ font: { size: 11 }, selectedColor: $r('sys.color.ohos_id_color_emphasize'),
                unselectedColor: $r('sys.color.ohos_id_color_text_secondary') })
            .iconStyle({ selectedColor: $r('sys.color.ohos_id_color_emphasize'),
                unselectedColor: $r('sys.color.ohos_id_color_text_secondary') });
    }

    @Builder
    testField(placeholder: Resource, type: InputType, enter: EnterKeyType) {
        ListItem({ style: ListItemStyle.CARD }) {
            TextInput({ placeholder: placeholder }).type(type).enterKeyType(enter)
                .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                .height(52).margin({ top: 4, bottom: 4 })
        }.height(undefined)
    }

    build() {
        Tabs({ barPosition: BarPosition.End, index: $$this.selectedTab, barModifier: this.tabBarModifier }) {
            TabContent() {
                SettingsPanel({ bottomInset: 80 })
            }.tabBar(this.tabStyle($r('app.media.ic_settings'), $r('app.string.settings')))
            TabContent() {
                Navigation() {
                    List({ space: 12 }) {
                        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                            this.testField($r('app.string.test_text'), InputType.Normal, EnterKeyType.Next)
                            this.testField($r('app.string.search'), InputType.Normal, EnterKeyType.Search)
                            this.testField($r('app.string.phone_number'), InputType.PhoneNumber, EnterKeyType.Next)
                            this.testField($r('app.string.password'), InputType.Password, EnterKeyType.Done)
                            ListItem({ style: ListItemStyle.CARD }) {
                                TextArea({ placeholder: $r('app.string.multiline_text') }).height(112)
                                    .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                                    .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                                    .margin({ top: 4, bottom: 4 })
                            }.height(undefined)
                        }
                    }.width('100%').height('100%').scrollBar(BarState.Auto).contentEndOffset(80)
                }.title($r('app.string.test_keyboard')).titleMode(NavigationTitleMode.Mini)
                    .mode(NavigationMode.Stack).hideBackButton(true)
            }.tabBar(this.tabStyle($r('app.media.ic_keyboard'), $r('app.string.test_keyboard')))
            TabContent() {
                Navigation() {
                    List({ space: 12 }) {
                        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                            ListItem({ style: ListItemStyle.CARD }) {
                                Column({ space: 10 }) {
                                    Text('HeliBoard').fontSize(20)
                                        .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                                    Text($r('app.string.app_version', APP_VERSION)).fontSize(14)
                                        .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                                    Text('GNU GPL v3').fontSize(14)
                                        .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                                }.padding(16).width('100%')
                            }.height(undefined)
                        }
                    }.width('100%').height('100%').scrollBar(BarState.Auto).contentEndOffset(80)
                }.title($r('app.string.about')).titleMode(NavigationTitleMode.Mini)
                    .mode(NavigationMode.Stack).hideBackButton(true)
            }.tabBar(this.tabStyle($r('app.media.ic_info'), $r('app.string.about')))
        }.barMode(BarMode.Fixed).barWidth('78%').barHeight(64).barOverlap(true)
            .barBackgroundColor($r('app.color.navigation_glass'))
            .barBackgroundBlurStyle(BlurStyle.COMPONENT_THIN)
            .animationDuration(180).width('100%').height('100%')
            .onChange((index: number) => { this.selectedTab = index; })
            .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
