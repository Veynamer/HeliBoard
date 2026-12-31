export interface VariantPanel {
    left: number;
    top: number;
    width: number;
    height: number;
    columns: number;
    cellWidth: number;
}

export function variantPanel(count: number, keyLeft: number, keyWidth: number, panelWidth: number,
    keyTop: number = 10000, panelHeight: number = 20000): VariantPanel {
    const available = Math.max(40, panelWidth - 8);
    const columns = Math.max(1, Math.min(count, 8, Math.floor((available - 8) / 32)));
    const cellWidth = Math.min(32, available - 8);
    const width = columns * cellWidth + 8;
    const height = Math.max(1, Math.ceil(count / columns)) * 40 + 8;
    const left = Math.max(4 - keyLeft, Math.min(keyWidth / 2 - width / 2, panelWidth - 4 - keyLeft - width));
    const top = Math.max(4, Math.min(keyTop - height - 6, panelHeight - height - 4)) - keyTop;
    return { left: left, top: top, width: width, height: height, columns: columns, cellWidth: cellWidth };
}

export function variantIndex(x: number, y: number, keyHeight: number, count: number, panel: VariantPanel): number {
    if (x < panel.left - 16 || x > panel.left + panel.width + 16 ||
        y < Math.min(-24, panel.top - 24) || y > Math.max(keyHeight + 24, panel.top + panel.height + 24) || count === 0) {
        return -1;
    }
    const column = Math.max(0, Math.min(panel.columns - 1, Math.floor((x - panel.left - 4) / panel.cellWidth)));
    const row = Math.max(0, Math.min(Math.ceil(count / panel.columns) - 1, Math.floor((y - panel.top - 4) / 40)));
    return Math.min(count - 1, row * panel.columns + column);
}
