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
    @StorageLink('settingsLaunchCode') launchCode: string = '';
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

    private text(resource: Resource): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringSync(resource.id);
    }

    private errorLabel(): string {
        const message = this.getUIContext().getHostContext()!.resourceManager.getStringByNameSync(this.error);
        return this.error === 'error_open_settings' && this.launchCode.length > 0 ?
            message + ' (' + this.launchCode + ')' : message;
    }

    @Builder
    toolbarButton(icon: string, label: Resource, action: () => void) {
        Button({ type: ButtonType.Circle }) {
            KeyIcon({ name: icon, iconSize: 22, tint: $r('app.color.keyboard_text') })
        }.width(36).height(28).backgroundColor(Color.Transparent)
            .padding(3).focusable(false).accessibilityText(label).onClick(action)
    }

    @Builder
    editAction(icon: string, label: Resource, command: string, enabled: boolean = true) {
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
                    this.mode === 'keys' ? $r('app.string.emoji') : $r('app.string.keys'), () => this.showMode(this.mode === 'keys' ? 'emoji' : 'keys'))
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
                        .focusable(false).accessibilityText($r('app.string.close_variants')).onClick(() => { this.alternatives = []; })
                } else {
                    Text(this.error.length > 0 ? this.errorLabel() : this.language === 'ru' ?
                        $r('app.string.language_russian') : $r('app.string.language_english'))
                        .fontSize(12).fontColor($r('app.color.keyboard_secondary'))
                        .layoutWeight(1).maxLines(1).textAlign(TextAlign.Center)
                }
                Button({ type: ButtonType.Circle }) {
                    KeyIcon({ name: 'more', iconSize: 22, tint: $r('app.color.keyboard_text') })
                }.width(36).height(28).padding(3).backgroundColor(Color.Transparent).focusable(false)
                    .accessibilityText($r('app.string.keyboard_actions'))
                    .bindMenu([
                        { value: this.text($r('app.string.settings')), action: () => {
                            this.resetPanel();
                            keyboardService.openSettings();
                        } },
                        { value: this.text($r('app.string.language_russian')), action: () => {
                            this.resetPanel();
                            keyboardService.selectLanguage('ru');
                        } },
                        { value: this.text($r('app.string.language_english')), action: () => {
                            this.resetPanel();
                            keyboardService.selectLanguage('en');
                        } },
                        { value: this.text($r('app.string.punctuation')), action: () => {
                            this.mode = 'keys';
                            this.alternatives = ['.', ',', '?', '!', ':', ';'];
                        } },
                        { value: this.text($r('app.string.editing')), action: () => this.showMode('edit') },
                        { value: this.text($r('app.string.hide_keyboard')), action: () => this.press('hide') }
                    ])
            }.height(28).width('100%').zIndex(0)
            if (this.mode === 'emoji') {
                EmojiPanel({ onInsert: (text: string) => this.press(text),
                    onVariants: (variants: string[]) => { this.alternatives = variants; } }).layoutWeight(1)
            } else if (this.mode === 'edit') {
                Column({ space: 8 }) {
                    Row({ space: 8 }) {
                        this.editAction('select', $r('app.string.select_all'), 'select_all', !this.sensitive)
                        this.editAction('copy', $r('app.string.copy'), 'copy', !this.sensitive)
                        this.editAction('cut', $r('app.string.cut'), 'cut', !this.sensitive)
                        this.editAction('edit', $r('app.string.paste'), 'paste')
                    }
                    Row({ space: 8 }) {
                        this.editAction('left', $r('app.string.cursor_left'), 'cursor_left')
                        this.editAction('up', $r('app.string.cursor_up'), 'cursor_up')
                        this.editAction('down', $r('app.string.cursor_down'), 'cursor_down')
                        this.editAction('right', $r('app.string.cursor_right'), 'cursor_right')
                    }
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
