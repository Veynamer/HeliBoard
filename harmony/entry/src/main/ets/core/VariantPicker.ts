export interface VariantCell {
    index: number;
    left: number;
    top: number;
}

export interface VariantPanel {
    left: number;
    top: number;
    width: number;
    height: number;
    columns: number;
    cellWidth: number;
    cellHeight: number;
    cells: VariantCell[];
}

export function variantPanel(count: number, keyLeft: number, keyWidth: number, panelWidth: number,
    keyTop: number = 10000, panelHeight: number = 20000): VariantPanel {
    const available = Math.max(40, panelWidth - 8);
    const limit = Math.max(1, Math.min(count, 8, Math.floor((available - 8) / 32)));
    const rows = Math.max(1, Math.ceil(count / limit));
    let columns = limit;
    while (columns > 1 && count % columns !== 0 && columns - count % columns >= rows) {
        columns--;
    }
    const cellWidth = Math.min(32, available - 8);
    const width = columns * cellWidth + 8;
    const rowCount = Math.max(1, Math.ceil(count / columns));
    const cellHeight = Math.min(40, Math.max(1, (panelHeight - 16) / rowCount));
    const height = rowCount * cellHeight + 8;
    const top = Math.max(4, Math.min(keyTop - height - 6, panelHeight - height - 4)) - keyTop;
    const preferred = Math.floor((columns - 1) / 2);
    let left = 0;
    let anchor = 0;
    let smallestError = Number.POSITIVE_INFINITY;
    let nearestColumn = Number.POSITIVE_INFINITY;
    for (let column = 0; column < columns; column++) {
        const centered = keyWidth / 2 - 4 - (column + 0.5) * cellWidth;
        const candidate = Math.max(4 - keyLeft, Math.min(centered, panelWidth - 4 - keyLeft - width));
        const error = Math.abs(candidate + 4 + (column + 0.5) * cellWidth - keyWidth / 2);
        const preference = Math.abs(column - preferred);
        if (error < smallestError || error === smallestError && preference < nearestColumn) {
            anchor = column;
            left = candidate;
            smallestError = error;
            nearestColumn = preference;
        }
    }
    const order: number[] = [anchor];
    for (let offset = 1; order.length < columns; offset++) {
        if (anchor + offset < columns) {
            order.push(anchor + offset);
        }
        if (anchor - offset >= 0) {
            order.push(anchor - offset);
        }
    }
    const cells: VariantCell[] = [];
    for (let index = 0; index < count; index++) {
        cells.push({ index: index, left: 4 + order[index % columns] * cellWidth,
            top: height - 4 - cellHeight - Math.floor(index / columns) * cellHeight });
    }
    return { left: left, top: top, width: width, height: height, columns: columns,
        cellWidth: cellWidth, cellHeight: cellHeight, cells: cells };
}

export function variantIndex(x: number, y: number, keyHeight: number, count: number, panel: VariantPanel): number {
    if (x < panel.left - 16 || x > panel.left + panel.width + 16 ||
        y < Math.min(-24, panel.top - 24) || y > Math.max(keyHeight + 24, panel.top + panel.height + 24) || count === 0) {
        return -1;
    }
    let nearest = -1;
    let distance = Number.POSITIVE_INFINITY;
    panel.cells.forEach((cell: VariantCell) => {
        const horizontal = Math.max(panel.left + cell.left - x, 0, x - panel.left - cell.left - panel.cellWidth);
        const vertical = Math.max(panel.top + cell.top - y, 0, y - panel.top - cell.top - panel.cellHeight);
        const candidate = horizontal * horizontal + vertical * vertical;
        if (candidate < distance) {
            nearest = cell.index;
            distance = candidate;
        }
    });
    return distance <= 24 * 24 || y >= panel.top + panel.height && y <= keyHeight + 24 ? nearest : -1;
}
