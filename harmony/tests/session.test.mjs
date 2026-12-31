import assert from 'node:assert/strict';
import { test } from 'node:test';
import { SessionQueue } from '../entry/src/main/ets/core/SessionQueue.ts';

test('rapid keystrokes reach the editor in order even when the first insert is asynchronous', async () => {
    const queue = new SessionQueue();
    const inserted = [];
    let release;
    const pending = new Promise(resolve => { release = resolve; });
    queue.enqueue(async () => { await pending; inserted.push('п'); }, assert.fail);
    const done = queue.enqueue(async () => { inserted.push('р'); }, assert.fail);
    await Promise.resolve();
    assert.deepEqual(inserted, []);
    release();
    await done;
    assert.deepEqual(inserted, ['п', 'р']);
});

test('switching input fields drops pending keystrokes from the previous session', async () => {
    const queue = new SessionQueue();
    const inserted = [];
    const stale = queue.enqueue(async () => { inserted.push('old'); }, assert.fail);
    queue.reset();
    await queue.enqueue(async () => { inserted.push('new'); }, assert.fail);
    await stale;
    assert.deepEqual(inserted, ['new']);
});

test('an editor failure does not block subsequent keystrokes', async () => {
    const queue = new SessionQueue();
    let errors = 0;
    let inserted = false;
    queue.enqueue(async () => { throw new Error('editor disconnected'); }, () => { errors++; });
    await queue.enqueue(async () => { inserted = true; }, assert.fail);
    assert.equal(errors, 1);
    assert.equal(inserted, true);
});

test('an in-flight failure from an old field cannot change the new field status', async () => {
    const queue = new SessionQueue();
    let reject;
    const pending = new Promise((resolve, fail) => { reject = fail; });
    let errors = 0;
    const stale = queue.enqueue(async () => pending, () => { errors++; });
    await Promise.resolve();
    queue.reset();
    await queue.enqueue(async () => {}, assert.fail);
    reject(new Error('old field closed'));
    await stale;
    assert.equal(errors, 0);
});
