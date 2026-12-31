import { NativePage } from './NativePage';
import { PAGE_TITLE_INSET, TAB_CONTENT_INSET } from './NativeDesign';

@Component
export struct TypingTest {
    private scroller: Scroller = new Scroller();

    @Builder
    testField(placeholder: Resource, type: InputType, enter: EnterKeyType) {
        ListItem({ style: ListItemStyle.CARD }) {
            TextInput({ placeholder: placeholder }).type(type).enterKeyType(enter)
                .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                .constraintSize({ minHeight: 56 }).margin({ top: 4, bottom: 4 })
        }.height(undefined)
    }

    @Builder
    fields() {
        List({ space: 12, scroller: this.scroller }) {
            ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                this.testField($r('app.string.test_text'), InputType.Normal, EnterKeyType.Next)
                this.testField($r('app.string.search'), InputType.Normal, EnterKeyType.Search)
                this.testField($r('app.string.email_address'), InputType.Email, EnterKeyType.Next)
                this.testField($r('app.string.phone_number'), InputType.PhoneNumber, EnterKeyType.Next)
                this.testField($r('app.string.number'), InputType.Number, EnterKeyType.Next)
                this.testField($r('app.string.password'), InputType.Password, EnterKeyType.Done)
                ListItem({ style: ListItemStyle.CARD }) {
                    TextArea({ placeholder: $r('app.string.multiline_text') }).height(144)
                        .fontSize(16).fontColor($r('sys.color.ohos_id_color_text_primary'))
                        .placeholderColor($r('sys.color.ohos_id_color_text_secondary'))
                        .margin({ top: 4, bottom: 4 })
                }.height(undefined)
            }
        }.width('100%').height('100%').scrollBar(BarState.Auto)
            .contentStartOffset(PAGE_TITLE_INSET + 8).contentEndOffset(TAB_CONTENT_INSET + 16)
    }

    build() {
        NativePage({ title: $r('app.string.test_keyboard'), scroller: this.scroller, content: (): void => this.fields() })
    }
}
