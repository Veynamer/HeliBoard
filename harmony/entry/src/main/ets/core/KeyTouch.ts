export class KeyTouch {
    active: boolean = false;
    held: boolean = false;
    dragged: boolean = false;
    private cursorX: number = 0;

    begin(position: number): void {
        this.active = true;
        this.held = false;
        this.dragged = false;
        this.cursorX = position;
    }

    moveSpace(position: number): number {
        if (!this.active) {
            return 0;
        }
        const distance = position - this.cursorX;
        const steps = Math.trunc(distance / 18);
        if (steps !== 0) {
            this.dragged = true;
            this.cursorX += steps * 18;
        }
        return steps;
    }

    hold(): boolean {
        if (!this.active || this.dragged) {
            return false;
        }
        this.held = true;
        return true;
    }

    release(): boolean {
        const tap = this.active && !this.held && !this.dragged;
        this.active = false;
        return tap;
    }

    cancel(): void {
        this.active = false;
    }
}
