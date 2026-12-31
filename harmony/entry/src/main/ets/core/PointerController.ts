import type { KeyFrame } from './KeyboardGeometry';
import { detectKey } from './KeyboardGeometry';
import type { VariantPanel } from './VariantPicker';
import { variantPanel, variantIndex } from './VariantPicker';

export interface PointerState {
    id: number;
    frame: KeyFrame | undefined;
    finished: boolean;
    held: boolean;
    dragged: boolean;
    cursorX: number;
    lastX: number;
    lastY: number;
    deadline: number;
    repeat: boolean;
    popup: VariantPanel | undefined;
    selected: number;
    popupOriginX: number;
    popupOriginY: number;
    popupMoved: boolean;
}

export class PointerController {
    frames: KeyFrame[] = [];
    pointers: PointerState[] = [];
    width: number = 0;
    height: number = 0;
    topInset: number = 36;
    holdDelay: number = 400;
    spaceSwipe: boolean = true;
    private layoutIdentity: string = '';
    onKey: (value: string) => void = () => {};
    onHoldShift: () => void = () => {};

    configure(holdDelay: number, spaceSwipe: boolean): boolean {
        if (this.holdDelay === holdDelay && this.spaceSwipe === spaceSwipe) {
            return false;
        }
        this.cancel();
        this.holdDelay = holdDelay;
        this.spaceSwipe = spaceSwipe;
        return true;
    }

    setLayout(frames: KeyFrame[], width: number, height: number): void {
        const identity = frames.map((frame: KeyFrame) => frame.id + ':' + frame.key.value.toLowerCase()).join('|');
        if (this.width !== width || this.height !== height || this.layoutIdentity !== identity) {
            this.cancel();
        }
        this.layoutIdentity = identity;
        this.frames = frames;
        this.width = width;
        this.height = height;
        this.pointers.forEach((pointer: PointerState) => {
            if (!pointer.finished && pointer.popup === undefined && pointer.frame !== undefined) {
                const frameId = pointer.frame.id;
                pointer.frame = frames.find((frame: KeyFrame) => frame.id === frameId);
            }
        });
    }

    down(id: number, x: number, y: number, now: number): void {
        if (this.pointers.some((pointer: PointerState) => pointer.id === id || pointer.popup !== undefined)) {
            return;
        }
        const frame = detectKey(this.frames, x, y, this.width, this.height);
        if (frame === undefined) {
            return;
        }
        const pointer: PointerState = { id: id, frame: frame, finished: false, held: false, dragged: false,
            cursorX: x, lastX: x, lastY: y, deadline: now + this.holdDelay, repeat: false, popup: undefined, selected: -1,
            popupOriginX: x, popupOriginY: y, popupMoved: false };
        this.pointers.push(pointer);
        if (frame.key.value === 'backspace' || frame.key.value === 'shift') {
            this.flushOlder(pointer);
            this.onKey(frame.key.value);
            pointer.finished = frame.key.value === 'shift';
            pointer.repeat = frame.key.value === 'backspace';
            if (pointer.repeat) {
                pointer.deadline = now + 400;
            }
        }
    }

    move(id: number, x: number, y: number, now: number): void {
        const pointer = this.pointers.find((item: PointerState) => item.id === id);
        if (pointer === undefined) {
            return;
        }
        const frame = pointer.frame;
        if (pointer.lastX === x && pointer.lastY === y) {
            return;
        }
        pointer.lastX = x;
        pointer.lastY = y;
        if (pointer.popup !== undefined && frame !== undefined) {
            const horizontal = x - pointer.popupOriginX;
            const vertical = y - pointer.popupOriginY;
            if (!pointer.popupMoved && horizontal * horizontal + vertical * vertical < 64) {
                return;
            }
            pointer.popupMoved = true;
            pointer.selected = variantIndex(x - frame.left, y - frame.top, frame.height,
                frame.key.alternatives.length, pointer.popup);
            return;
        }
        if (pointer.finished) {
            return;
        }
        if (frame?.key.value === ' ') {
            if (y < -8 || y > this.height + 8) {
                pointer.frame = undefined;
                pointer.deadline = Number.POSITIVE_INFINITY;
                return;
            }
            if (!this.spaceSwipe) {
                return;
            }
            const steps = Math.trunc((x - pointer.cursorX) / 18);
            if (steps !== 0) {
                pointer.dragged = true;
                pointer.deadline = Number.POSITIVE_INFINITY;
                pointer.cursorX += steps * 18;
                for (let step = 0; step < Math.min(12, Math.abs(steps)); step++) {
                    this.onKey(steps < 0 ? 'cursor_left' : 'cursor_right');
                }
            }
            return;
        }
        const next = detectKey(this.frames, x, y, this.width, this.height, frame);
        if (frame?.id !== next?.id) {
            pointer.frame = next;
            pointer.cursorX = x;
            pointer.deadline = now + this.holdDelay;
            pointer.repeat = false;
            pointer.held = false;
            if (next?.key.value === 'backspace') {
                this.flushOlder(pointer);
                this.onKey('backspace');
                pointer.repeat = true;
                pointer.deadline = now + 400;
            }
        }
    }

    up(id: number, x: number, y: number, now: number): void {
        const pointer = this.pointers.find((item: PointerState) => item.id === id);
        if (pointer === undefined) {
            return;
        }
        this.move(id, x, y, now);
        this.flushOlder(pointer);
        this.commit(pointer);
        this.pointers = this.pointers.filter((item: PointerState) => item.id !== id);
    }

    advance(now: number): void {
        this.pointers.slice().forEach((pointer: PointerState) => {
            const frame = pointer.frame;
            if (frame === undefined || pointer.deadline > now || pointer.held || !this.pointers.includes(pointer)) {
                return;
            }
            if (pointer.repeat) {
                this.onKey('backspace');
                pointer.deadline = now + 50;
            } else if (frame.key.value === 'shift') {
                pointer.held = true;
                this.onHoldShift();
            } else if (!pointer.finished && frame.key.alternatives.length > 0) {
                this.flushOlder(pointer);
                pointer.held = true;
                pointer.popup = variantPanel(frame.key.alternatives.length, frame.left, frame.width, this.width,
                    frame.top + this.topInset, this.height + this.topInset);
                pointer.selected = 0;
                pointer.popupOriginX = pointer.lastX;
                pointer.popupOriginY = pointer.lastY;
            } else {
                pointer.deadline = Number.POSITIVE_INFINITY;
            }
        });
    }

    nextDeadline(): number {
        return this.pointers.reduce((deadline: number, pointer: PointerState) => {
            return pointer.held || pointer.frame === undefined ? deadline : Math.min(deadline, pointer.deadline);
        }, Number.POSITIVE_INFINITY);
    }

    cancel(id: number | undefined = undefined): void {
        this.pointers = id === undefined ? [] : this.pointers.filter((pointer: PointerState) => pointer.id !== id);
    }

    private flushOlder(pointer: PointerState): void {
        const older = this.pointers.slice(0, this.pointers.indexOf(pointer));
        older.forEach((item: PointerState) => {
            if (item.frame?.key.value !== 'shift') {
                this.commit(item);
            }
        });
    }

    private commit(pointer: PointerState): void {
        if (pointer.finished) {
            return;
        }
        pointer.finished = true;
        pointer.deadline = Number.POSITIVE_INFINITY;
        const frame = pointer.frame;
        if (frame === undefined || pointer.dragged || pointer.repeat) {
            return;
        }
        if (pointer.popup !== undefined) {
            pointer.popup = undefined;
            if (pointer.selected >= 0) {
                this.onKey(frame.key.alternatives[pointer.selected]);
            }
        } else if (!pointer.held) {
            this.onKey(frame.key.value);
        }
    }
}
