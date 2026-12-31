import { EMOJI_CATEGORIES, EmojiCategory, EmojiEntry } from '../core/EmojiData';

@Component
export struct EmojiPanel {
    onInsert: (text: string) => void = () => {};
    onVariants: (variants: string[]) => void = () => {};
    @State category: string = EMOJI_CATEGORIES[0].id;
    @State entries: EmojiEntry[] = EMOJI_CATEGORIES[0].entries;

    build() {
        Column({ space: 6 }) {
            Scroll() {
                Row({ space: 5 }) {
                    ForEach(EMOJI_CATEGORIES, (category: EmojiCategory) => {
                        Button({ type: ButtonType.Normal }) {
                            Text(category.icon).fontSize(23).fontColor($r('app.color.keyboard_text'))
                                .maxLines(1).textAlign(TextAlign.Center).width('100%').height('100%')
                        }
                            .width(39).height(36).padding(0).flexShrink(0).borderRadius(12)
                            .backgroundColor(this.category === category.id ? $r('app.color.keyboard_control') : Color.Transparent)
                            .accessibilityText(this.getUIContext().getHostContext()!.resourceManager
                                .getStringByNameSync('emoji_' + category.id.toLowerCase()))
                            .focusable(false)
                            .onClick(() => {
                                this.category = category.id;
                                this.entries = category.entries;
                            })
                    }, (category: EmojiCategory) => category.id)
                }
            }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').height(38)
            Grid() {
                ForEach(this.entries, (entry: EmojiEntry) => {
                    GridItem() {
                        Text(entry.text).fontSize(27).fontColor($r('app.color.keyboard_text'))
                            .maxLines(1).width('100%').height(42).textAlign(TextAlign.Center)
                            .borderRadius(9)
                            .gesture(GestureGroup(GestureMode.Exclusive,
                                LongPressGesture().onAction(() => {
                                    if (entry.variants.length > 0) {
                                        this.onVariants(entry.variants);
                                    }
                                }),
                                TapGesture().onAction(() => this.onInsert(entry.text))
                            ))
                    }
                }, (entry: EmojiEntry) => entry.text)
            }.columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr').rowsGap(2).columnsGap(2).layoutWeight(1)
        }.width('100%').height('100%')
    }
}
