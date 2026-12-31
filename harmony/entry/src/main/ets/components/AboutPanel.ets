import { APP_VERSION } from '../core/AppInfo';
import { NativePage } from './NativePage';
import { PAGE_TITLE_INSET, TAB_CONTENT_INSET } from './NativeDesign';

@Component
export struct AboutPanel {
    private scroller: Scroller = new Scroller();

    @Builder
    information() {
        List({ space: 12, scroller: this.scroller }) {
            ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                ListItem({ style: ListItemStyle.CARD }) {
                    Column({ space: 12 }) {
                        Text('HeliBoard').fontSize(24).fontWeight(FontWeight.Medium)
                            .fontColor($r('sys.color.ohos_id_color_text_primary')).width('100%')
                        Text($r('app.string.app_version', APP_VERSION)).fontSize(16)
                            .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                        Text('GNU GPL v3').fontSize(16)
                            .fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
                    }.padding(20).width('100%')
                }.height(undefined)
            }
        }.width('100%').height('100%').scrollBar(BarState.Auto)
            .contentStartOffset(PAGE_TITLE_INSET + 8).contentEndOffset(TAB_CONTENT_INSET + 16)
    }

    build() {
        NativePage({ title: $r('app.string.about'), scroller: this.scroller, content: (): void => this.information() })
    }
}
