export class SessionQueue {
    private generation: number = 0;
    private tail: Promise<void> = Promise.resolve();

    reset(): void {
        this.generation += 1;
        this.tail = Promise.resolve();
    }

    enqueue(operation: () => Promise<void>, onError: () => void): Promise<void> {
        const generation = this.generation;
        this.tail = this.tail.then(async () => {
            if (generation === this.generation) {
                await operation();
            }
        }).catch(() => {
            if (generation === this.generation) {
                onError();
            }
        });
        return this.tail;
    }
}
