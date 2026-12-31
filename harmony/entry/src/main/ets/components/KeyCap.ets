import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { KeyTouch } from '../core/KeyTouch';
import { VariantPanel, variantPanel, variantIndex } from '../core/VariantPicker';
import { KeyIcon } from './KeyIcon';

@Component
export struct KeyCap {
    @Prop keyData: KeyboardKey;
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop sensitive: boolean = true;
    @Prop shiftActive: boolean = false;
    @Prop previewEdge: string = '';
    @Prop firstRow: boolean = false;
    @Prop panelWidth: number = 360;
    @Prop panelTop: number = 0;
    @Prop panelHeight: number = 280;
    onKey: (value: string) => void = () => {};
    onHold: (key: KeyboardKey) => void = () => {};
    onPressedChange: (pressed: boolean) => void = () => {};
    @State pressed: boolean = false;
    @State preview: boolean = false;
    @State variantRows: string[][] = [];
    @State selectedAlternative: number = -1;
    @State variantGeometry: VariantPanel = variantPanel(0, 0, 40, 360);
    private touch: KeyTouch = new KeyTouch();
    private holdTimer: number = -1;
    private repeatTimer: number = -1;
    private keyWidth: number = 40;
    private keyHeight: number = 44;
    private keyLeft: number = 0;
    private keyTop: number = 0;
    private lastTouch: number = 0;

    aboutToDisappear(): void {
        this.cancel();
    }

    private stopTimers(): void {
        clearTimeout(this.holdTimer);
        clearInterval(this.repeatTimer);
        this.holdTimer = -1;
        this.repeatTimer = -1;
    }

    private cancel(): void {
        this.stopTimers();
        this.touch.cancel();
        this.setPressed(false);
        this.preview = false;
        this.variantRows = [];
        this.selectedAlternative = -1;
        this.lastTouch = Date.now();
    }

    private hold(): void {
        if (!this.touch.hold()) {
            return;
        }
        this.preview = false;
        if (this.keyData.value === 'backspace') {
            this.repeatTimer = setInterval(() => this.onKey('backspace'), 65);
        } else if (this.keyData.alternatives.length > 0) {
            this.variantGeometry = variantPanel(this.keyData.alternatives.length, this.keyLeft, this.keyWidth, this.panelWidth,
                this.keyTop - this.panelTop, this.panelHeight);
            const rows: string[][] = [];
            for (let index = 0; index < this.keyData.alternatives.length; index += this.variantGeometry.columns) {
                rows.push(this.keyData.alternatives.slice(index, index + this.variantGeometry.columns));
            }
            this.variantRows = rows;
            this.selectedAlternative = 0;
        } else {
            this.onHold(this.keyData);
        }
    }

    private setPressed(pressed: boolean): void {
        if (this.pressed !== pressed) {
            this.pressed = pressed;
            this.onPressedChange(pressed);
        }
    }

    private handleTouch(event: TouchEvent): void {
        const point = event.changedTouches[0];
        this.lastTouch = Date.now();
        if (event.type === TouchType.Down && point !== undefined) {
            this.stopTimers();
            this.touch.begin(point.x);
            this.setPressed(true);
            this.preview = this.options.keyPreview && !this.sensitive && this.keyData.value.length === 1 && this.keyData.value !== ' ';
            if (this.keyData.value === 'backspace') {
                this.onKey('backspace');
            }
            if (this.keyData.value === 'backspace' || this.keyData.value === 'shift' || this.keyData.alternatives.length > 0) {
                this.holdTimer = setTimeout(() => this.hold(), 380);
            }
        } else if (event.type === TouchType.Move && point !== undefined) {
            if (this.variantRows.length > 0) {
                this.selectedAlternative = variantIndex(point.x, point.y, this.keyHeight,
                    this.keyData.alternatives.length, this.variantGeometry);
            } else if (this.keyData.value === ' ') {
                const steps = this.touch.moveSpace(point.x);
                for (let step = 0; step < Math.min(Math.abs(steps), 12); step++) {
                    this.onKey(steps < 0 ? 'cursor_left' : 'cursor_right');
                }
            } else if (point.x < -18 || point.x > this.keyWidth + 18 || point.y < -24 || point.y > this.keyHeight + 24) {
                this.cancel();
            }
        } else if (event.type === TouchType.Up) {
            const alternative = this.variantRows.length > 0 && this.selectedAlternative >= 0 ?
                this.keyData.alternatives[this.selectedAlternative] : '';
            const tap = this.touch.release();
            this.stopTimers();
            this.setPressed(false);
            this.preview = false;
            this.variantRows = [];
            this.selectedAlternative = -1;
            if (alternative.length > 0) {
                this.onKey(alternative);
            } else if (tap && this.keyData.value !== 'backspace') {
                this.onKey(this.keyData.value);
            }
        } else if (event.type === TouchType.Cancel) {
            this.cancel();
        }
    }

    private keyBackgroundColor(): ResourceColor {
        if (this.pressed) {
            return $r('app.color.keyboard_pressed');
        }
        if (this.keyData.value === 'enter') {
            return $r('app.color.keyboard_action');
        }
        if (this.keyData.value === 'shift' && this.shiftActive) {
            return $r('app.color.keyboard_shift');
        }
        return this.keyData.icon.length > 0 || this.keyData.value === 'symbols' || this.keyData.value === 'more' ?
            $r('app.color.keyboard_control') : $r('app.color.keyboard_key');
    }

    private foreground(): ResourceColor {
        if (this.keyData.value === 'enter') {
            return $r('app.color.keyboard_on_action');
        }
        return this.keyData.value === 'shift' && this.shiftActive ?
            $r('app.color.keyboard_on_shift') : $r('app.color.keyboard_text');
    }

    build() {
        Stack({ alignContent: Alignment.Center }) {
            Stack({ alignContent: Alignment.Center }) {
                if (this.keyData.icon.length > 0) {
                    KeyIcon({ name: this.keyData.value === 'shift' && this.shiftActive && this.keyData.icon === 'shift' ?
                        'shift_on' : this.keyData.icon, iconSize: 22, tint: this.foreground() })
                } else {
                    Text(this.keyData.value === ' ' ? '' : this.keyData.label)
                        .fontSize(this.keyData.label.length > 1 ? 15 : 23)
                        .fontWeight(this.keyData.value === ' ' ? FontWeight.Medium : FontWeight.Regular)
                        .fontColor(this.foreground())
                        .maxLines(1)
                }
            }
            .width('100%').height('100%')
            .backgroundColor(this.keyBackgroundColor())
            .borderRadius(9)
            .scale({ x: this.pressed ? 0.98 : 1, y: this.pressed ? 0.98 : 1 })
            .animation({ duration: this.options.animations ? 65 : 0, curve: Curve.EaseOut })
            if (this.preview) {
                Text(this.keyData.label)
                    .fontSize(32).fontWeight(FontWeight.Regular).textAlign(TextAlign.Center)
                    .fontColor($r('app.color.keyboard_preview_text'))
                    .width(52).height(60)
                    .backgroundColor($r('app.color.keyboard_preview'))
                    .backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
                    .borderRadius(10)
                    .border({ width: 0.5, color: $r('app.color.keyboard_key_edge') })
                    .shadow({ radius: 5, color: $r('app.color.keyboard_shadow'), offsetY: 2 })
                    .position({ x: this.previewEdge === 'start' ? 0 : this.previewEdge === 'end' ? '100%' : '50%',
                        y: this.firstRow ? -30 : -54 })
                    .translate({ x: this.previewEdge === 'start' ? 0 : this.previewEdge === 'end' ? -52 : -26 })
                    .transition(TransitionEffect.OPACITY.animation({
                        duration: this.options.animations ? 60 : 0, curve: Curve.EaseOut
                    }))
                    .hitTestBehavior(HitTestMode.None)
            }
            if (this.variantRows.length > 0) {
                Column() {
                    ForEach(this.variantRows, (row: string[], rowIndex: number) => {
                        Row() {
                            ForEach(row, (alternative: string, columnIndex: number) => {
                                Text(alternative).fontSize(23)
                                    .fontColor(this.selectedAlternative === rowIndex * this.variantGeometry.columns + columnIndex ?
                                        Color.White : $r('app.color.keyboard_preview_text'))
                                    .textAlign(TextAlign.Center).maxLines(1)
                                    .width(this.variantGeometry.cellWidth).height(40).borderRadius(7)
                                    .backgroundColor(this.selectedAlternative === rowIndex * this.variantGeometry.columns + columnIndex ?
                                        $r('sys.color.ohos_id_color_emphasize') : Color.Transparent)
                            }, (alternative: string) => alternative)
                        }.width('100%')
                    }, (_row: string[], rowIndex: number) => String(rowIndex))
                }.padding(4).width(this.variantGeometry.width).height(this.variantGeometry.height)
                    .backgroundColor($r('app.color.keyboard_preview')).backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
                    .borderRadius(10).border({ width: 0.5, color: $r('app.color.keyboard_key_edge') })
                    .shadow({ radius: 5, color: $r('app.color.keyboard_shadow'), offsetY: 2 })
                    .position({ x: this.variantGeometry.left, y: this.variantGeometry.top })
                    .hitTestBehavior(HitTestMode.None)
            }
        }
        .width('100%').height('100%')
        .clip(false)
        .focusable(false)
        .accessibilityText(this.keyData.label)
        .accessibilityLevel('yes')
        .onClick(() => {
            if (Date.now() - this.lastTouch > 500) {
                this.onKey(this.keyData.value);
            }
        })
        .onAreaChange((_old: Area, area: Area) => {
            this.keyWidth = Number(area.width);
            this.keyHeight = Number(area.height);
            this.keyLeft = Number(area.globalPosition.x);
            this.keyTop = Number(area.globalPosition.y);
        })
        .onTouch((event: TouchEvent) => this.handleTouch(event))
    }
}
