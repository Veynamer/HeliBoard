import { KeyboardKey } from '../core/KeyboardModel';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { KeyFrame, keyboardFrames } from '../core/KeyboardGeometry';
import { PointerController, PointerState } from '../core/PointerController';
import { VariantCell, VariantPanel, variantPanel } from '../core/VariantPicker';
import { KeyCap } from './KeyCap';

@Component
export struct KeyboardSurface {
    @Prop @Watch('applyOptions') options: KeyboardOptions = new KeyboardOptions();
    @Prop @Watch('resetContext') inputContext: string = '';
    @Prop @Watch('updateLayout') layoutToken: string = '';
    @Prop @Watch('updateLayout') staggerRow: number = -1;
    @Prop shiftActive: boolean = false;
    @Prop sensitive: boolean = true;
    onKey: (value: string) => void = () => {};
    onHoldShift: () => void = () => {};
    readRows: () => KeyboardKey[][] = () => [];
    @State frames: KeyFrame[] = [];
    @State pressedIds: string[] = [];
    @State previewText: string = '';
    @State previewLeft: number = 0;
    @State previewTop: number = 0;
    @State popupValues: string[] = [];
    @State popupGeometry: VariantPanel = variantPanel(0, 0, 40, 360);
    @State popupLeft: number = 0;
    @State popupTop: number = 0;
    @State popupSelected: number = -1;
    private controller: PointerController = new PointerController();
    private surfaceWidth: number = 0;
    private surfaceHeight: number = 0;
    private timer: number = -1;
    private lastTouch: number = 0;

    aboutToAppear(): void {
        this.applyOptions();
        this.controller.onKey = (value: string) => this.dispatch(value);
        this.controller.onHoldShift = () => {
            this.onHoldShift();
            this.updateLayout();
        };
    }

    aboutToDisappear(): void {
        this.resetContext();
    }

    private applyOptions(): void {
        if (this.controller.configure(this.options.longPressDelay, this.options.spaceSwipe)) {
            clearTimeout(this.timer);
            this.publish();
        }
    }

    private resetContext(): void {
        clearTimeout(this.timer);
        this.controller.cancel();
        this.publish();
    }

    private updateLayout(): void {
        if (this.surfaceWidth <= 0 || this.surfaceHeight <= 0) {
            return;
        }
        this.frames = keyboardFrames(this.readRows(), this.surfaceWidth, this.surfaceHeight, this.staggerRow);
        this.controller.setLayout(this.frames, this.surfaceWidth, this.surfaceHeight);
        this.publish();
    }

    private dispatch(value: string): void {
        this.onKey(value);
        this.updateLayout();
    }

    private schedule(): void {
        clearTimeout(this.timer);
        const deadline = this.controller.nextDeadline();
        if (Number.isFinite(deadline)) {
            this.timer = setTimeout(() => {
                this.controller.advance(Date.now());
                this.publish();
                this.schedule();
            }, Math.max(1, deadline - Date.now()));
        }
    }

    private publish(): void {
        this.pressedIds = this.controller.pointers.filter((pointer: PointerState) => pointer.frame !== undefined)
            .map((pointer: PointerState) => pointer.frame!.id);
        this.previewText = '';
        this.popupValues = [];
        this.controller.pointers.forEach((pointer: PointerState) => {
            const frame = pointer.frame;
            if (frame === undefined || pointer.finished || pointer.dragged) {
                return;
            }
            if (pointer.popup !== undefined) {
                this.popupValues = frame.key.alternatives;
                this.popupGeometry = pointer.popup;
                this.popupLeft = frame.left + pointer.popup.left;
                this.popupTop = frame.top + pointer.popup.top;
                this.popupSelected = pointer.selected;
            } else if (!pointer.held && this.options.keyPreview && !this.sensitive &&
                frame.key.value.length === 1 && frame.key.value !== ' ') {
                this.previewText = frame.key.label;
                this.previewLeft = Math.max(0, Math.min(this.surfaceWidth - 52, frame.left + frame.width / 2 - 26));
                this.previewTop = Math.max(-32, frame.top - 54);
            }
        });
        if (this.popupValues.length > 0) {
            this.previewText = '';
        }
    }

    private handleTouch(event: TouchEvent): void {
        this.lastTouch = Date.now();
        if (event.type === TouchType.Cancel) {
            this.resetContext();
            return;
        }
        event.changedTouches.forEach((point: TouchObject) => {
            if (event.type === TouchType.Down) {
                this.controller.down(point.id, point.x, point.y, this.lastTouch);
            } else if (event.type === TouchType.Move) {
                this.controller.move(point.id, point.x, point.y, this.lastTouch);
            } else if (event.type === TouchType.Up) {
                this.controller.up(point.id, point.x, point.y, this.lastTouch);
            }
        });
        this.publish();
        this.schedule();
    }

    build() {
        Stack({ alignContent: Alignment.TopStart }) {
            ForEach(this.frames, (frame: KeyFrame) => {
                KeyCap({ keyData: frame.key, options: this.options, shiftActive: this.shiftActive,
                    pressed: this.pressedIds.includes(frame.id), cellHeight: frame.height,
                    onActivate: (value: string) => {
                        if (Date.now() - this.lastTouch > 500) {
                            this.dispatch(value);
                        }
                    } }).width(frame.width).height(frame.height).position({ x: frame.left, y: frame.top })
                    .hitTestBehavior(HitTestMode.None)
            }, (frame: KeyFrame) => frame.id + ':' + frame.key.value + ':' + frame.key.label + ':' + frame.key.icon +
                ':' + frame.left + ':' + frame.width + ':' + frame.height)
            if (this.previewText.length > 0) {
                Text(this.previewText).fontSize('32vp').textAlign(TextAlign.Center)
                    .fontColor($r('app.color.keyboard_preview_text')).width(52).height(60)
                    .backgroundColor($r('app.color.keyboard_preview')).backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
                    .borderRadius(10).border({ width: 0.5, color: $r('app.color.keyboard_key_edge') })
                    .shadow({ radius: 5, color: $r('app.color.keyboard_shadow'), offsetY: 2 })
                    .position({ x: this.previewLeft, y: this.previewTop }).zIndex(1)
                    .transition(TransitionEffect.OPACITY.animation({
                        duration: this.options.animations ? 60 : 0, curve: Curve.EaseOut
                    }))
                    .hitTestBehavior(HitTestMode.None)
            }
            if (this.popupValues.length > 0) {
                Stack({ alignContent: Alignment.TopStart }) {
                    ForEach(this.popupGeometry.cells, (cell: VariantCell) => {
                        Text(this.popupValues[cell.index]).fontSize(Math.min(23, this.popupGeometry.cellHeight * 0.58) + 'vp')
                            .maxLines(1).textAlign(TextAlign.Center)
                            .fontColor(this.popupSelected === cell.index ? Color.White : $r('app.color.keyboard_preview_text'))
                            .width(this.popupGeometry.cellWidth).height(this.popupGeometry.cellHeight).borderRadius(7)
                            .backgroundColor(this.popupSelected === cell.index ?
                                $r('sys.color.ohos_id_color_emphasize') : Color.Transparent)
                            .position({ x: cell.left, y: cell.top })
                    }, (cell: VariantCell) => String(cell.index))
                }.width(this.popupGeometry.width).height(this.popupGeometry.height)
                    .backgroundColor($r('app.color.keyboard_preview')).backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
                    .borderRadius(10).border({ width: 0.5, color: $r('app.color.keyboard_key_edge') })
                    .shadow({ radius: 5, color: $r('app.color.keyboard_shadow'), offsetY: 2 })
                    .position({ x: this.popupLeft, y: this.popupTop }).zIndex(2).hitTestBehavior(HitTestMode.None)
            }
        }.width('100%').height('100%').clip(false).hitTestBehavior(HitTestMode.Block)
            .onAreaChange((_old: Area, area: Area) => {
                this.surfaceWidth = Number(area.width);
                this.surfaceHeight = Number(area.height);
                this.updateLayout();
            })
            .onTouch((event: TouchEvent) => this.handleTouch(event))
    }
}
