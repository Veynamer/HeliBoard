import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { KeyIcon } from './KeyIcon';

@Component
export struct KeyCap {
    @Prop keyData: KeyboardKey;
    @Prop options: KeyboardOptions = new KeyboardOptions();
    @Prop shiftActive: boolean = false;
    @Prop pressed: boolean = false;
    @Prop cellHeight: number = 50;
    onActivate: (value: string) => void = () => {};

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

    private accessibleLabel(): string {
        return this.keyData.value === 'backspace' ? this.getUIContext().getHostContext()!
            .resourceManager.getStringSync($r('app.string.delete_key').id) : this.keyData.label;
    }

    build() {
        Stack({ alignContent: Alignment.Center }) {
            Stack({ alignContent: Alignment.Center }) {
                if (this.keyData.icon.length > 0) {
                    KeyIcon({ name: this.keyData.value === 'shift' && this.shiftActive && this.keyData.icon === 'shift' ?
                        'shift_on' : this.keyData.icon, iconSize: Math.min(22, this.cellHeight * 0.48), tint: this.foreground() })
                } else {
                    Text(this.keyData.value === ' ' ? '' : this.keyData.label)
                        .fontSize(Math.min((this.keyData.label.length > 1 ? 15 : 23) * this.options.fontScale,
                            this.cellHeight * 0.55) + 'vp')
                        .fontColor(this.foreground()).maxLines(1).textAlign(TextAlign.Center)
                }
                if (this.options.showHints && this.keyData.hint.length > 0) {
                    Text(this.keyData.hint).fontSize(9).fontColor($r('app.color.keyboard_secondary'))
                        .position({ right: 4, top: 2 }).hitTestBehavior(HitTestMode.None)
                }
            }.width('100%').height('100%').borderRadius(8)
                .backgroundColor(this.keyBackgroundColor())
                .animation({ duration: this.options.animations ? 65 : 0, curve: Curve.EaseOut })
        }.width('100%').height('100%').padding({ left: 2.5, right: 2.5, top: 4, bottom: 4 })
            .focusable(false).accessibilityText(this.accessibleLabel()).accessibilityLevel('yes')
            .onClick(() => this.onActivate(this.keyData.value))
    }
}
