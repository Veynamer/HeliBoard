import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { keyboardService } from '../inputmethod/KeyboardService';
import { settingsStore } from '../settings/SettingsStore';
import { KeyCap } from '../components/KeyCap';
import { KeyIcon } from '../components/KeyIcon';
import { EmojiPanel } from '../components/EmojiPanel';
import { SettingsPanel } from '../components/SettingsPanel';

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
    toolbarButton(icon: string, label: string, action: () => void, selected: boolean = false) {
        Button({ type: ButtonType.Circle }) {
            KeyIcon({ name: icon, iconSize: 21, tint: selected ? $r('app.color.accent') : $r('app.color.text_secondary') })
        }.width(36).height(34).backgroundColor(selected ? $r('app.color.key_control') : Color.Transparent)
            .padding(6).focusable(false).accessibilityText(label).onClick(action)
    }

    @Builder
    editAction(icon: string, label: string, command: string, enabled: boolean = true) {
        Button({ type: ButtonType.Normal }) {
            Column({ space: 6 }) {
                KeyIcon({ name: icon })
                Text(label).fontSize(12).fontColor($r('app.color.text_primary'))
            }.width('100%').padding(12)
        }.layoutWeight(1).borderRadius(16).backgroundColor($r('app.color.key_background'))
            .enabled(enabled).focusable(false).onClick(() => this.press(command))
    }

    build() {
        Column({ space: 7 }) {
            Row({ space: 3 }) {
                if (this.alternatives.length > 0) {
                    Scroll() {
                        Row({ space: 5 }) {
                            ForEach(this.alternatives, (alternative: string) => {
                                Button(alternative, { type: ButtonType.Normal })
                                    .fontSize(23).fontColor($r('app.color.text_primary'))
                                    .backgroundColor($r('app.color.key_background')).borderRadius(10)
                                    .height(34).constraintSize({ minWidth: 40 }).padding({ left: 10, right: 10 })
                                    .focusable(false).onClick(() => this.press(alternative))
                            })
                        }
                    }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).layoutWeight(1)
                    this.toolbarButton('keyboard', 'Закрыть варианты', () => { this.alternatives = []; })
                } else {
                    this.toolbarButton(this.mode === 'emoji' ? 'keyboard' : 'smile', 'Emoji', () => this.showMode('emoji'), this.mode === 'emoji')
                    this.toolbarButton('edit', 'Редактирование', () => this.showMode('edit'), this.mode === 'edit')
                    this.toolbarButton('settings', 'Настройки', () => this.showMode('settings'), this.mode === 'settings')
                    Blank()
                    Text(this.error.length > 0 ? 'Ошибка ввода' : this.mode === 'settings' ? 'Настройки' : 'RU · EN')
                        .fontSize(11).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_secondary'))
                    this.toolbarButton('down', 'Скрыть клавиатуру', () => this.press('hide'))
                }
            }.height(36).width('100%').zIndex(0)
            if (this.mode === 'emoji') {
                EmojiPanel({ onInsert: (text: string) => this.press(text),
                    onVariants: (variants: string[]) => { this.alternatives = variants; } }).layoutWeight(1)
            } else if (this.mode === 'settings') {
                Scroll() {
                    SettingsPanel({ options: this.options, onChange: (options: KeyboardOptions) => {
                        keyboardService.updateOptions(options);
                    } })
                }.layoutWeight(1).scrollBar(BarState.Auto).borderRadius(16).backgroundColor($r('app.color.surface'))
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
                        .fontSize(12).fontColor($r('app.color.text_secondary')).textAlign(TextAlign.Center).layoutWeight(1)
                }.layoutWeight(1)
            } else {
                ForEach(this.rows, (row: KeyboardKey[], rowIndex: number) => {
                    Row({ space: 5 }) {
                        if (keyboardService.model.language === 'en' && rowIndex === (this.options.numberRow ? 2 : 1) &&
                            keyboardService.model.layer === 'letters') {
                            Blank().layoutWeight(0.45)
                        }
                        ForEach(row, (key: KeyboardKey, keyIndex: number) => {
                            KeyCap({ keyData: key, options: this.options, sensitive: this.sensitive,
                                onPressedChange: (pressed: boolean) => this.updatePressedKey(rowIndex, keyIndex, pressed),
                                onKey: (value: string) => this.press(value),
                                onHold: (held: KeyboardKey) => {
                                    if (held.value === 'shift') {
                                        keyboardService.lockShift();
                                    } else {
                                        this.alternatives = held.alternatives;
                                    }
                                } })
                                .layoutWeight(key.weight).height('100%')
                                .zIndex(this.activeKeyId === rowIndex + ':' + keyIndex ? 1 : 0)
                        }, (_key: KeyboardKey, keyIndex: number) => String(keyIndex))
                        if (keyboardService.model.language === 'en' && rowIndex === (this.options.numberRow ? 2 : 1) &&
                            keyboardService.model.layer === 'letters') {
                            Blank().layoutWeight(0.45)
                        }
                    }.width('100%').layoutWeight(1).clip(false)
                        .zIndex(this.activeKeyId.startsWith(rowIndex + ':') ? 1 : 0)
                }, (_row: KeyboardKey[], index: number) => this.session + ':' + index)
            }
        }
        .padding({ top: 2, left: 5, right: 5, bottom: 8 })
        .width('100%').height('100%').backgroundColor($r('app.color.panel_background'))
    }
}
