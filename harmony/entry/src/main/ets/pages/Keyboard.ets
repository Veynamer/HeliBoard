import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { keyboardService } from '../inputmethod/KeyboardService';
import { settingsStore } from '../settings/SettingsStore';
import { KeyCap } from '../components/KeyCap';
import { KeyIcon } from '../components/KeyIcon';
import { EmojiPanel } from '../components/EmojiPanel';

@Entry
@Component
struct Keyboard {
    @StorageLink('keyboardRevision') @Watch('refresh') revision: number = 0;
    @StorageLink('keyboardSession') @Watch('resetPanel') session: number = 0;
    @StorageLink('keyboardError') error: string = '';
    @StorageLink('sensitiveEditor') sensitive: boolean = true;
    @State rows: KeyboardKey[][] = [];
    @State alternatives: string[] = [];
    @State options: KeyboardOptions = new KeyboardOptions();
    @State mode: string = 'keys';
    @State activeKeyId: string = '';
    @State layoutToken: string = '';
    @State language: string = 'ru';
    @State layer: string = 'letters';
    @State shiftActive: boolean = false;
    @State panelWidth: number = 360;
    @State panelTop: number = 0;
    @State panelHeight: number = 280;

    aboutToAppear(): void {
        this.refresh();
    }

    private resetPanel(): void {
        this.activeKeyId = '';
        this.mode = 'keys';
        this.alternatives = [];
    }

    private refresh(): void {
        this.rows = keyboardService.model.rows();
        this.options = settingsStore.options.copy();
        this.layoutToken = keyboardService.model.viewToken();
        this.language = keyboardService.model.language;
        this.layer = keyboardService.model.layer;
        this.shiftActive = keyboardService.model.shift !== 'off';
    }

    private press(value: string): void {
        this.alternatives = [];
        keyboardService.press(value);
    }

    private showMode(mode: string): void {
        this.activeKeyId = '';
        this.mode = this.mode === mode ? 'keys' : mode;
        this.alternatives = [];
    }

    private updatePressedKey(rowIndex: number, keyIndex: number, pressed: boolean): void {
        const keyId = rowIndex + ':' + keyIndex;
        if (pressed) {
            this.activeKeyId = keyId;
        } else if (this.activeKeyId === keyId) {
            this.activeKeyId = '';
        }
    }

    @Builder
    toolbarButton(icon: string, label: string, action: () => void) {
        Button({ type: ButtonType.Circle }) {
            KeyIcon({ name: icon, iconSize: 22, tint: $r('app.color.keyboard_text') })
        }.width(36).height(28).backgroundColor(Color.Transparent)
            .padding(3).focusable(false).accessibilityText(label).onClick(action)
    }

    @Builder
    editAction(icon: string, label: string, command: string, enabled: boolean = true) {
        Button({ type: ButtonType.Normal }) {
            Column({ space: 6 }) {
                KeyIcon({ name: icon, tint: $r('app.color.keyboard_text') })
                Text(label).fontSize(12).fontColor($r('app.color.keyboard_text'))
            }.width('100%').padding(12)
        }.layoutWeight(1).borderRadius(10).backgroundColor($r('app.color.keyboard_key'))
            .enabled(enabled).focusable(false).onClick(() => this.press(command))
    }

    build() {
        Column({ space: 8 }) {
            Row({ space: 4 }) {
                this.toolbarButton(this.mode === 'keys' ? 'smile' : 'keyboard',
                    this.mode === 'keys' ? 'Emoji' : 'Клавиши', () => this.showMode(this.mode === 'keys' ? 'emoji' : 'keys'))
                if (this.alternatives.length > 0) {
                    Scroll() {
                        Row({ space: 6 }) {
                            ForEach(this.alternatives, (alternative: string) => {
                                Button(alternative, { type: ButtonType.Normal })
                                    .fontSize(23).fontColor($r('app.color.keyboard_text'))
                                    .backgroundColor($r('app.color.keyboard_key')).borderRadius(8)
                                    .height(28).constraintSize({ minWidth: 38 }).padding({ left: 8, right: 8 })
                                    .focusable(false).onClick(() => this.press(alternative))
                            })
                        }
                    }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).layoutWeight(1)
                        .backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
                    Button('×').fontSize(22).height(28).width(32).padding(0)
                        .fontColor($r('app.color.keyboard_secondary')).backgroundColor(Color.Transparent)
                        .focusable(false).accessibilityText('Закрыть варианты').onClick(() => { this.alternatives = []; })
                } else {
                    Text(this.error.length > 0 ? this.error : this.language === 'ru' ? 'Русский' : 'English')
                        .fontSize(12).fontColor($r('app.color.keyboard_secondary'))
                        .layoutWeight(1).maxLines(1).textAlign(TextAlign.Center)
                }
                Button({ type: ButtonType.Circle }) {
                    KeyIcon({ name: 'more', iconSize: 22, tint: $r('app.color.keyboard_text') })
                }.width(36).height(28).padding(3).backgroundColor(Color.Transparent).focusable(false)
                    .accessibilityText('Действия клавиатуры')
                    .bindMenu([
                        { value: 'Русский', action: () => {
                            this.resetPanel();
                            keyboardService.selectLanguage('ru');
                        } },
                        { value: 'English', action: () => {
                            this.resetPanel();
                            keyboardService.selectLanguage('en');
                        } },
                        { value: 'Знаки препинания', action: () => {
                            this.mode = 'keys';
                            this.alternatives = ['.', ',', '?', '!', ':', ';'];
                        } },
                        { value: 'Редактирование', action: () => this.showMode('edit') },
                        { value: 'Настройки', action: () => {
                            this.resetPanel();
                            keyboardService.openSettings();
                        } },
                        { value: 'Скрыть клавиатуру', action: () => this.press('hide') }
                    ])
            }.height(28).width('100%').zIndex(0)
            if (this.mode === 'emoji') {
                EmojiPanel({ onInsert: (text: string) => this.press(text),
                    onVariants: (variants: string[]) => { this.alternatives = variants; } }).layoutWeight(1)
            } else if (this.mode === 'edit') {
                Column({ space: 8 }) {
                    Row({ space: 8 }) {
                        this.editAction('select', 'Выделить', 'select_all', !this.sensitive)
                        this.editAction('copy', 'Копировать', 'copy', !this.sensitive)
                        this.editAction('cut', 'Вырезать', 'cut', !this.sensitive)
                        this.editAction('edit', 'Вставить', 'paste')
                    }
                    Row({ space: 8 }) {
                        this.editAction('left', 'Влево', 'cursor_left')
                        this.editAction('up', 'Вверх', 'cursor_up')
                        this.editAction('down', 'Вниз', 'cursor_down')
                        this.editAction('right', 'Вправо', 'cursor_right')
                    }
                    Text('Проведите по пробелу для перемещения курсора')
                        .fontSize(12).fontColor($r('app.color.keyboard_secondary')).textAlign(TextAlign.Center).layoutWeight(1)
                }.layoutWeight(1)
            } else {
                ForEach(this.rows, (row: KeyboardKey[], rowIndex: number) => {
                    Row({ space: 5 }) {
                        if (this.language === 'en' && rowIndex === (this.options.numberRow ? 2 : 1) &&
                            this.layer === 'letters') {
                            Blank().layoutWeight(0.45)
                        }
                        ForEach(row, (key: KeyboardKey, keyIndex: number) => {
                            KeyCap({ keyData: key, options: this.options, sensitive: this.sensitive,
                                shiftActive: this.shiftActive, firstRow: rowIndex === 0, panelWidth: this.panelWidth,
                                panelTop: this.panelTop, panelHeight: this.panelHeight,
                                previewEdge: keyIndex === 0 ? 'start' : keyIndex === row.length - 1 ? 'end' : '',
                                onPressedChange: (pressed: boolean) => this.updatePressedKey(rowIndex, keyIndex, pressed),
                                onKey: (value: string) => this.press(value),
                                onHold: (held: KeyboardKey) => {
                                    if (held.value === 'shift') {
                                        keyboardService.lockShift();
                                    }
                                } })
                                .layoutWeight(key.weight).height('100%')
                                .zIndex(this.activeKeyId === rowIndex + ':' + keyIndex ? 1 : 0)
                        }, (_key: KeyboardKey, keyIndex: number) => String(keyIndex))
                        if (this.language === 'en' && rowIndex === (this.options.numberRow ? 2 : 1) &&
                            this.layer === 'letters') {
                            Blank().layoutWeight(0.45)
                        }
                    }.width('100%').layoutWeight(1).clip(false)
                        .zIndex(this.activeKeyId.startsWith(rowIndex + ':') ? 1 : 0)
                }, (_row: KeyboardKey[], index: number) => this.session + ':' + this.layoutToken + ':' + index)
            }
        }
        .padding({ top: 6, left: 4, right: 4, bottom: 4 })
        .width('100%').height('100%').backgroundColor($r('app.color.keyboard_background'))
        .onAreaChange((_old: Area, area: Area) => {
            this.panelWidth = Number(area.width);
            this.panelTop = Number(area.globalPosition.y);
            this.panelHeight = Number(area.height);
        })
    }
}
