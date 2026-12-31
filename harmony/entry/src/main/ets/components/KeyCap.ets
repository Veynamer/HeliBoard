import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { KeyTouch } from '../core/KeyTouch';
import { KeyIcon } from './KeyIcon';

@Component
export struct KeyCap {
    @Prop key: KeyboardKey;
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop sensitive: boolean = true;
    onKey: (value: string) => void = () => {};
    onHold: (key: KeyboardKey) => void = () => {};
    @State pressed: boolean = false;
    @State preview: boolean = false;
    private touch: KeyTouch = new KeyTouch();
    private holdTimer: number = -1;
    private repeatTimer: number = -1;
    private keyWidth: number = 40;
    private keyHeight: number = 44;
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
        this.pressed = false;
        this.preview = false;
        this.lastTouch = Date.now();
    }

    private hold(): void {
        if (!this.touch.hold()) {
            return;
        }
        this.preview = false;
        if (this.key.value === 'backspace') {
            this.repeatTimer = setInterval(() => this.onKey('backspace'), 65);
        } else {
            this.onHold(this.key);
        }
    }

    private handleTouch(event: TouchEvent): void {
        const point = event.changedTouches[0];
        this.lastTouch = Date.now();
        if (event.type === TouchType.Down && point !== undefined) {
            this.stopTimers();
            this.touch.begin(point.x);
            this.pressed = true;
            this.preview = this.options.keyPreview && !this.sensitive && this.key.value.length === 1 && this.key.value !== ' ';
            if (this.key.value === 'backspace') {
                this.onKey('backspace');
            }
            if (this.key.value === 'backspace' || this.key.value === 'shift' || this.key.alternatives.length > 0) {
                this.holdTimer = setTimeout(() => this.hold(), 380);
            }
        } else if (event.type === TouchType.Move && point !== undefined) {
            if (this.key.value === ' ') {
                const steps = this.touch.moveSpace(point.x);
                for (let step = 0; step < Math.min(Math.abs(steps), 12); step++) {
                    this.onKey(steps < 0 ? 'cursor_left' : 'cursor_right');
                }
            } else if (point.x < -18 || point.x > this.keyWidth + 18 || point.y < -24 || point.y > this.keyHeight + 24) {
                this.cancel();
            }
        } else if (event.type === TouchType.Up) {
            const tap = this.touch.release();
            this.stopTimers();
            this.pressed = false;
            this.preview = false;
            if (tap && this.key.value !== 'backspace') {
                this.onKey(this.key.value);
            }
        } else if (event.type === TouchType.Cancel) {
            this.cancel();
        }
    }

    private background(): ResourceColor {
        if (this.pressed) {
            return $r('app.color.key_pressed');
        }
        if (this.key.value === 'enter' || (this.key.value === 'shift' && this.key.icon === 'caps')) {
            return $r('app.color.accent');
        }
        return this.key.icon.length > 0 || this.key.value === 'symbols' || this.key.value === 'more' ?
            $r('app.color.key_control') : $r('app.color.key_background');
    }

    private foreground(): ResourceColor {
        return this.key.value === 'enter' || this.key.icon === 'caps' ? $r('app.color.on_accent') : $r('app.color.text_primary');
    }

    build() {
        Stack({ alignContent: Alignment.Center }) {
            Stack({ alignContent: Alignment.Center }) {
                if (this.key.icon.length > 0) {
                    KeyIcon({ name: this.key.icon, tint: this.foreground() })
                } else {
                    Text(this.key.label)
                        .fontSize(this.key.value === ' ' ? 13 : this.key.label.length > 1 ? 14 : 23)
                        .fontWeight(this.key.value === ' ' ? FontWeight.Medium : FontWeight.Regular)
                        .fontColor(this.foreground())
                        .maxLines(1)
                }
                if (this.key.hint.length > 0) {
                    Text(this.key.hint).fontSize(9).fontColor($r('app.color.text_secondary'))
                        .position({ right: 5, top: 3 })
                }
            }
            .width('100%').height('100%')
            .backgroundColor(this.background())
            .borderRadius(this.key.value === ' ' ? 16 : 9)
            .scale({ x: this.pressed ? 0.94 : 1, y: this.pressed ? 0.95 : 1 })
            .animation({ duration: this.options.animations ? 85 : 0, curve: Curve.EaseOut })
            if (this.key.value.length === 1 && this.key.value !== ' ') {
                Text(this.key.label)
                    .fontSize(30).fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.on_accent'))
                    .width(48).height(57)
                    .backgroundColor($r('app.color.accent'))
                    .borderRadius(13)
                    .shadow({ radius: 8, color: '#25000000', offsetY: 3 })
                    .position({ x: '50%', y: -48 }).translate({ x: -24 })
                    .opacity(this.preview ? 1 : 0)
                    .scale({ x: this.preview ? 1 : 0.8, y: this.preview ? 1 : 0.8 })
                    .animation({ duration: this.options.animations ? 75 : 0, curve: Curve.EaseOut })
                    .hitTestBehavior(HitTestMode.None)
            }
        }
        .width('100%').height('100%')
        .focusable(false)
        .accessibilityText(this.key.label)
        .accessibilityLevel('yes')
        .onClick(() => {
            if (Date.now() - this.lastTouch > 500) {
                this.onKey(this.key.value);
            }
        })
        .onAreaChange((_old: Area, area: Area) => {
            this.keyWidth = Number(area.width);
            this.keyHeight = Number(area.height);
        })
        .onTouch((event: TouchEvent) => this.handleTouch(event))
    }
}
