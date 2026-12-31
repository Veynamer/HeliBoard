import { KeyboardOptions } from '../core/KeyboardOptions';
import { keyboardService } from '../inputmethod/KeyboardService';
import { settingsStore } from '../settings/SettingsStore';
import { KeyboardSurface } from '../components/KeyboardSurface';
import { KeyIcon } from '../components/KeyIcon';
import { EmojiPanel } from '../components/EmojiPanel';

@Entry
@Component
struct Keyboard {
    @StorageLink('keyboardRevision') @Watch('refresh') revision: number = 0;
    @StorageLink('keyboardSession') @Watch('resetPanel') session: number = 0;
    @StorageLink('keyboardError') error: string = '';
    @StorageLink('sensitiveEditor') sensitive: boolean = true;
    @State alternatives: string[] = [];
    @State options: KeyboardOptions = new KeyboardOptions();
    @State mode: string = 'keys';
    @State layoutToken: string = '';
    @State language: string = 'ru';
    @State layer: string = 'letters';
    @State shiftActive: boolean = false;

    aboutToAppear(): void {
        this.refresh();
    }

    private resetPanel(): void {
        this.mode = 'keys';
        this.alternatives = [];
    }

    private refresh(): void {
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
        this.mode = this.mode === mode ? 'keys' : mode;
        this.alternatives = [];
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
                KeyboardSurface({ options: this.options, sensitive: this.sensitive,
                    readRows: () => keyboardService.model.rows(),
                    shiftActive: this.shiftActive, layoutToken: this.layoutToken,
                    inputContext: this.session + ':' + this.language + ':' + this.layer + ':' + this.options.numberRow,
                    staggerRow: this.language === 'en' && this.layer === 'letters' ? (this.options.numberRow ? 2 : 1) : -1,
                    onKey: (value: string) => this.press(value),
                    onHoldShift: () => keyboardService.lockShift() }).layoutWeight(1).zIndex(1)
            }
        }
        .padding({ top: 6, left: 4, right: 4, bottom: 4 })
        .width('100%').height('100%').backgroundColor($r('app.color.keyboard_background'))
    }
}
