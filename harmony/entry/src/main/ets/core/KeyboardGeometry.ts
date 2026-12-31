import type { KeyboardKey } from './KeyboardModel';

export interface KeyFrame {
    id: string;
    key: KeyboardKey;
    left: number;
    top: number;
    width: number;
    height: number;
}

export function keyboardFrames(rows: KeyboardKey[][], width: number, height: number, staggerRow: number = -1): KeyFrame[] {
    const frames: KeyFrame[] = [];
    const rowHeight = (height + 8) / Math.max(1, rows.length);
    rows.forEach((row: KeyboardKey[], rowIndex: number) => {
        const inset = rowIndex === staggerRow ? 0.45 : 0;
        const total = row.reduce((weight: number, key: KeyboardKey) => weight + key.weight, inset * 2);
        const unit = width / Math.max(1, total);
        let left = inset * unit;
        row.forEach((key: KeyboardKey, column: number) => {
            frames.push({ id: rowIndex + ':' + column, key: key, left: left, top: rowIndex * rowHeight - 4,
                width: key.weight * unit, height: rowHeight });
            left += key.weight * unit;
        });
    });
    return frames;
}

export function distanceToFrameSquared(frame: KeyFrame, x: number, y: number): number {
    const horizontal = Math.max(frame.left - x, 0, x - frame.left - frame.width);
    const vertical = Math.max(frame.top - y, 0, y - frame.top - frame.height);
    return horizontal * horizontal + vertical * vertical;
}

export function detectKey(frames: KeyFrame[], x: number, y: number, width: number, height: number,
    current: KeyFrame | undefined = undefined): KeyFrame | undefined {
    if (x < -8 || x > width + 8 || y < -8 || y > height + 8) {
        return undefined;
    }
    if (current !== undefined && distanceToFrameSquared(current, x, y) < 64) {
        return current;
    }
    let nearest: KeyFrame | undefined = undefined;
    let distance = Number.POSITIVE_INFINITY;
    frames.forEach((frame: KeyFrame) => {
        const candidate = distanceToFrameSquared(frame, x, y);
        if (candidate < distance) {
            nearest = frame;
            distance = candidate;
        }
    });
    return nearest;
}
