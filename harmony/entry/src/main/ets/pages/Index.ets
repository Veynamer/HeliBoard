import { CommonModifier } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import { HdsTabs } from '@kit.UIDesignKit';
import { SettingsPanel } from '../components/SettingsPanel';
import { TypingTest } from '../components/TypingTest';
import { AboutPanel } from '../components/AboutPanel';
import { USE_HDS_FLOATING_TABS, TAB_CONTENT_INSET } from '../components/NativeDesign';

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

    @Builder
    tabs() {
        TabContent() {
            SettingsPanel({ bottomInset: TAB_CONTENT_INSET })
        }.tabBar(BottomTabBarStyle.of($r('app.media.ic_settings'), $r('app.string.settings')))
        TabContent() {
            TypingTest()
        }.tabBar(BottomTabBarStyle.of($r('app.media.ic_keyboard'), $r('app.string.test_keyboard')))
        TabContent() {
            AboutPanel()
        }.tabBar(BottomTabBarStyle.of($r('app.media.ic_info'), $r('app.string.about')))
    }

    build() {
        Column() {
            if (USE_HDS_FLOATING_TABS) {
                HdsTabs({ barPosition: BarPosition.End, index: $$this.selectedTab }) {
                    this.tabs()
                }.barOverlap(true).vertical(false)
                    .barFloatingStyle({ barWidth: { smallWidth: 300, mediumWidth: 340, largeWidth: 360 }, barBottomMargin: 8 })
                    .onChange((index: number) => { this.selectedTab = index; }).width('100%').height('100%')
            } else {
                Tabs({ barPosition: BarPosition.End, index: $$this.selectedTab, barModifier: this.tabBarModifier }) {
                    this.tabs()
                }.barMode(BarMode.Fixed).barWidth('78%').barHeight(64).barOverlap(true)
                    .barBackgroundColor($r('app.color.navigation_glass'))
                    .barBackgroundBlurStyle(BlurStyle.COMPONENT_THIN).animationDuration(180)
                    .onChange((index: number) => { this.selectedTab = index; }).width('100%').height('100%')
            }
        }.width('100%').height('100%').backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
