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
    const base = landscape ? 210 : 266;
    const numberRow = options.numberRow ? 38 : 0;
    const scale = Math.max(0.85, Math.min(1.25, options.height));
    return Math.round(Math.min((base + numberRow) * scale * safeDensity, height * (landscape ? 0.65 : 0.48)));
}
