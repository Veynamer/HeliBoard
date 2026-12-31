import { KeyboardKey } from '../core/KeyboardModel';
import { keyboardService } from '../inputmethod/KeyboardService';

@Entry
@Component
struct Keyboard {
    @StorageLink('keyboardRevision') @Watch('refresh') revision: number = 0;
    @StorageLink('keyboardError') error: string = '';
    @State rows: KeyboardKey[][] = [];
    @State alternatives: string[] = [];

    aboutToAppear(): void {
        this.refresh();
    }

    private refresh(): void {
        this.rows = keyboardService.model.rows();
        this.alternatives = [];
    }

    private press(value: string): void {
        keyboardService.press(value);
        this.refresh();
    }

    private longPress(key: KeyboardKey): void {
        if (key.value === 'backspace') {
            this.press('backspace');
        } else if (key.value === 'shift') {
            keyboardService.model.shift = 'locked';
            this.refresh();
        } else if (key.alternatives.length > 0) {
            this.alternatives = key.alternatives;
        }
    }

    @Builder
    keyButton(key: KeyboardKey) {
        Text(key.label)
            .fontSize(key.label.length > 1 ? 13 : 21)
            .fontColor(key.value === 'enter' ? '#182329' : '#eef4f1')
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .layoutWeight(key.weight)
            .height('100%')
            .backgroundColor(key.value === 'enter' ? '#a4e5ce' : '#34434a')
            .borderRadius(7)
            .focusable(false)
            .accessibilityText(key.value === 'backspace' ? 'Удалить' : key.label)
            .gesture(
                GestureGroup(GestureMode.Exclusive,
                    LongPressGesture({ repeat: key.value === 'backspace', duration: 400 })
                        .onAction(() => this.longPress(key)),
                    TapGesture().onAction(() => this.press(key.value))
                )
            )
    }

    build() {
        Column({ space: 5 }) {
            Row({ space: 5 }) {
                if (this.alternatives.length > 0) {
                    ForEach(this.alternatives, (alternative: string) => {
                        Button(alternative, { type: ButtonType.Normal })
                            .fontSize(18)
                            .fontColor('#a4e5ce')
                            .backgroundColor('#34434a')
                            .layoutWeight(1)
                            .height(30)
                            .focusable(false)
                            .onClick(() => this.press(alternative))
                    })
                    Button('×').height(30).onClick(() => { this.alternatives = []; })
                } else {
                    Text(this.error.length > 0 ? this.error : 'HeliBoard · Harmony')
                        .fontSize(12)
                        .fontColor('#a4e5ce')
                        .layoutWeight(1)
                    Button('⌄')
                        .height(30)
                        .backgroundColor('#34434a')
                        .focusable(false)
                        .accessibilityText('Скрыть клавиатуру')
                        .onClick(() => this.press('hide'))
                }
            }.height(32).width('100%')
            ForEach(this.rows, (row: KeyboardKey[]) => {
                Row({ space: 4 }) {
                    ForEach(row, (key: KeyboardKey) => {
                        this.keyButton(key)
                    }, (key: KeyboardKey) => key.value + ':' + key.label)
                }.width('100%').layoutWeight(1)
            })
        }
        .padding({ top: 4, left: 4, right: 4, bottom: 6 })
        .width('100%')
        .height('100%')
        .backgroundColor('#182329')
    }
}
