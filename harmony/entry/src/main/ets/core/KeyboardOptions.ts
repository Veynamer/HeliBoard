export class KeyboardOptions {
    numberRow: boolean = false;
    keyPreview: boolean = true;
    animations: boolean = true;
    height: number = 1;

    copy(): KeyboardOptions {
        const options = new KeyboardOptions();
        options.numberRow = this.numberRow;
        options.keyPreview = this.keyPreview;
        options.animations = this.animations;
        options.height = this.height;
        return options;
    }
}

export function keyboardHeight(width: number, height: number, density: number, options: KeyboardOptions): number {
    const safeDensity = Math.max(1, density);
    const landscape = width > height;
    const rowHeight = landscape ? 28 : Math.max(34, Math.min(42, width / safeDensity * 0.108));
    const rows = options.numberRow ? 5 : 4;
    const base = 38 + rows * (rowHeight + 8);
    const scale = Math.max(0.85, Math.min(1.25, options.height));
    return Math.round(Math.min(base * scale * safeDensity, height * (landscape ? 0.65 : 0.44)));
}
