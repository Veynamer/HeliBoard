import { HdsNavigation, HdsNavigationTitleMode } from '@kit.UIDesignKit';
import { USE_HDS_NAVIGATION, nativeTitleBar } from './NativeDesign';

@Component
export struct NativePage {
    @Prop title: ResourceStr = '';
    scroller: Scroller = new Scroller();
    @BuilderParam content: () => void = this.emptyContent;

    @Builder
    emptyContent() {}

    build() {
        Column() {
            if (USE_HDS_NAVIGATION) {
                HdsNavigation() {
                    this.content()
                }.titleBar(nativeTitleBar(this.title)).titleMode(HdsNavigationTitleMode.MINI)
                    .hideBackButton(true).mode(NavigationMode.Stack).bindToScrollable([this.scroller])
                    .width('100%').height('100%')
            } else {
                Navigation() {
                    this.content()
                }.title(this.title).titleMode(NavigationTitleMode.Mini)
                    .hideBackButton(true).mode(NavigationMode.Stack).width('100%').height('100%')
            }
        }.width('100%').height('100%').backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
