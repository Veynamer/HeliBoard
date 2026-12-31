import assert from 'node:assert/strict';
import { test } from 'node:test';
import { KeyboardModel } from '../entry/src/main/ets/core/KeyboardModel.ts';
import { keyboardFrames, detectKey } from '../entry/src/main/ets/core/KeyboardGeometry.ts';
import { PointerController } from '../entry/src/main/ets/core/PointerController.ts';

function keyboard(language = 'ru') {
    const model = new KeyboardModel();
    model.language = language;
    const controller = new PointerController();
    const events = [];
    const refresh = () => controller.setLayout(keyboardFrames(model.rows(), 352, 200, language === 'en' ? 1 : -1), 352, 200);
    controller.onKey = value => { events.push(value); model.press(value); refresh(); };
    controller.onHoldShift = () => { model.shift = 'locked'; refresh(); };
    refresh();
    const point = value => {
        const frame = controller.frames.find(frame => frame.key.value === value);
        assert.ok(frame, value);
        return [frame.left + frame.width / 2, frame.top + frame.height / 2];
    };
    return { model, controller, events, refresh, point };
}

test('unchanged options preserve active overlapping touches when the UI refreshes', () => {
    const { controller, point, events } = keyboard();
    controller.down(1, ...point('е'), 0);
    assert.equal(controller.configure(400, true), false);
    controller.down(2, ...point('т'), 10);
    assert.equal(controller.configure(400, true), false);
    controller.up(2, ...point('т'), 20);
    controller.up(1, ...point('е'), 30);
    assert.deepEqual(events, ['е', 'т']);
});

test('changing gesture options cancels old holds without entering their letters', () => {
    const { controller, point, events } = keyboard();
    controller.down(1, ...point('е'), 0);
    assert.equal(controller.configure(750, false), true);
    controller.advance(1000);
    controller.up(1, ...point('е'), 1010);
    assert.equal(controller.pointers.length, 0);
    assert.equal(controller.holdDelay, 750);
    assert.equal(controller.spaceSwipe, false);
    assert.deepEqual(events, []);
});

test('the configured long-press delay controls opening variants', () => {
    const { controller, point } = keyboard();
    controller.holdDelay = 750;
    controller.down(1, ...point('е'), 0);
    controller.advance(749);
    assert.equal(controller.pointers[0].popup, undefined);
    controller.advance(750);
    assert.ok(controller.pointers[0].popup);
});

test('disabled space swipe leaves the cursor alone and inserts a single space', () => {
    const { controller, point, events } = keyboard();
    controller.spaceSwipe = false;
    const [horizontal, vertical] = point(' ');
    controller.down(1, horizontal, vertical, 0);
    controller.move(1, horizontal + 60, vertical, 50);
    controller.up(1, horizontal + 60, vertical, 100);
    assert.deepEqual(events, [' ']);
});

test('hit cells cover visual gutters, staggered row edges and the whole keyboard', () => {
    for (const language of ['ru', 'en']) {
        const { controller } = keyboard(language);
        for (let horizontal = 0; horizontal <= 352; horizontal += 2) {
            for (let vertical = 0; vertical <= 200; vertical += 2) {
                assert.ok(detectKey(controller.frames, horizontal, vertical, 352, 200));
            }
        }
        assert.equal(detectKey(controller.frames, -9, 20, 352, 200), undefined);
    }
});

test('a physical pointer commits once and cancellation never inserts text', () => {
    const { controller, events, point } = keyboard();
    controller.down(7, ...point('а'), 0);
    controller.up(7, ...point('а'), 50);
    controller.up(7, ...point('а'), 60);
    controller.down(7, ...point('б'), 100);
    controller.cancel(7);
    controller.advance(1000);
    controller.up(7, ...point('б'), 1010);
    assert.deepEqual(events, ['а']);
    assert.equal(controller.nextDeadline(), Infinity);
});

test('two thumbs preserve press order regardless of which finger is lifted first', () => {
    for (const releaseOrder of [[3, 9], [9, 3]]) {
        const { controller, events, point } = keyboard();
        const first = point('п');
        const second = point('р');
        controller.down(3, ...first, 0);
        controller.down(9, ...second, 20);
        for (const pointerId of releaseOrder) {
            controller.up(pointerId, ...(pointerId === 3 ? first : second), 50);
        }
        assert.deepEqual(events, ['п', 'р']);
        assert.equal(controller.pointers.length, 0);
    }
});

test('phantom-released pointers cannot type again after moving or holding', () => {
    const { controller, events, point } = keyboard();
    controller.down(1, ...point('е'), 0);
    controller.down(2, ...point('т'), 10);
    controller.up(2, ...point('т'), 20);
    controller.move(1, ...point('р'), 30);
    controller.advance(1000);
    controller.up(1, ...point('р'), 1010);
    assert.deepEqual(events, ['е', 'т']);
});

test('sliding to an adjacent letter retargets instead of cancelling the whole press', () => {
    const { controller, events, point } = keyboard();
    controller.down(1, ...point('а'), 0);
    controller.move(1, ...point('п'), 20);
    controller.up(1, ...point('п'), 50);
    assert.deepEqual(events, ['п']);
});

test('eight-vp hysteresis prevents accidental key changes near a boundary', () => {
    const { controller } = keyboard();
    const first = controller.frames[0];
    const edge = first.left + first.width;
    controller.down(1, edge - 1, 20, 0);
    controller.move(1, edge + 7, 20, 10);
    assert.equal(controller.pointers[0].frame.id, first.id);
    controller.move(1, edge + 9, 20, 20);
    assert.notEqual(controller.pointers[0].frame.id, first.id);
});

test('leaving the keyboard cancels a tap and returning can target another key', () => {
    const { controller, events, point } = keyboard();
    controller.down(1, ...point('а'), 0);
    controller.move(1, -40, 20, 10);
    controller.up(1, -40, 20, 20);
    controller.down(2, ...point('а'), 30);
    controller.move(2, -40, 20, 40);
    controller.move(2, ...point('п'), 50);
    controller.up(2, ...point('п'), 60);
    assert.deepEqual(events, ['п']);
});

test('backspace fires immediately, waits 400ms, then repeats at 50ms without an extra release', () => {
    const { controller, events, point } = keyboard();
    const position = point('backspace');
    controller.down(1, ...position, 0);
    assert.deepEqual(events, ['backspace']);
    controller.advance(399);
    assert.equal(events.length, 1);
    controller.advance(400);
    controller.advance(449);
    assert.equal(events.length, 2);
    controller.advance(450);
    controller.up(1, ...position, 460);
    controller.advance(1000);
    assert.deepEqual(events, ['backspace', 'backspace', 'backspace']);
});

test('a resize or editor cancellation stops pending repeats and popups', () => {
    const { controller, events, point } = keyboard();
    controller.down(1, ...point('backspace'), 0);
    controller.setLayout(controller.frames, 700, 160);
    controller.advance(1000);
    assert.deepEqual(events, ['backspace']);
    assert.equal(controller.pointers.length, 0);
});

test('space dragging moves the cursor in bounded steps and never inserts a trailing space', () => {
    const { controller, events, point } = keyboard();
    const [horizontal, vertical] = point(' ');
    controller.down(1, horizontal, vertical, 0);
    controller.move(1, horizontal + 37, vertical, 20);
    controller.move(1, horizontal + 18, vertical, 30);
    controller.up(1, horizontal + 18, vertical, 50);
    assert.deepEqual(events, ['cursor_right', 'cursor_right', 'cursor_left']);
    controller.down(2, horizontal, vertical, 100);
    controller.up(2, horizontal + 4, vertical, 120);
    assert.equal(events.at(-1), ' ');
});

test('holding a letter without moving chooses its default variant, not the base letter', () => {
    const { controller, events, point } = keyboard();
    const position = point('е');
    controller.down(1, ...position, 0);
    controller.advance(399);
    assert.equal(controller.pointers[0].popup, undefined);
    controller.advance(400);
    assert.ok(controller.pointers[0].popup);
    controller.up(1, ...position, 420);
    assert.deepEqual(events, ['ё']);
});

test('small finger jitter after opening a popup keeps the default variant selected', () => {
    const { controller, events, point } = keyboard();
    const [horizontal, vertical] = point('е');
    controller.down(1, horizontal, vertical, 0);
    controller.advance(400);
    controller.move(1, horizontal + 2, vertical + 2, 410);
    controller.up(1, horizontal + 3, vertical + 1, 420);
    assert.deepEqual(events, ['ё']);
});

test('visual row insets do not add an extra bottom or top keyboard gap', () => {
    const { controller } = keyboard();
    assert.equal(controller.frames[0].top + 4, 0);
    const last = controller.frames.at(-1);
    assert.equal(last.top + last.height - 4, 200);
});

test('every imported variant is reachable by sliding, without also inserting the base character', () => {
    for (const language of ['ru', 'en']) {
        const { model } = keyboard(language);
        for (const key of model.rows().flat().filter(key => key.alternatives.length > 0)) {
            for (let index = 0; index < key.alternatives.length; index++) {
                const { controller, events, point } = keyboard(language);
                controller.down(1, ...point(key.value), 0);
                controller.advance(400);
                const pointer = controller.pointers[0];
                const cell = pointer.popup.cells[index];
                const horizontal = pointer.frame.left + pointer.popup.left + cell.left + pointer.popup.cellWidth / 2;
                const vertical = pointer.frame.top + pointer.popup.top + cell.top + 20;
                controller.move(1, horizontal, vertical, 410);
                controller.up(1, horizontal, vertical, 420);
                assert.deepEqual(events, [key.alternatives[index]], key.value + ':' + index);
            }
        }
    }
});

test('moving far from a popup cancels the selection and additional fingers cannot steal it', () => {
    const { controller, events, point } = keyboard();
    controller.down(1, ...point('е'), 0);
    controller.advance(400);
    controller.down(2, ...point('т'), 410);
    assert.equal(controller.pointers.length, 1);
    controller.move(1, -80, -80, 420);
    controller.up(1, -80, -80, 430);
    assert.deepEqual(events, []);
});

test('Shift updates the next finger and a long hold locks caps without a second Shift tap', () => {
    const { controller, events, point, model } = keyboard();
    const shift = point('shift');
    controller.down(1, ...shift, 0);
    assert.equal(model.shift, 'once');
    controller.down(2, ...point('А'), 20);
    controller.up(2, ...point('А'), 40);
    controller.up(1, ...shift, 50);
    assert.deepEqual(events, ['shift', 'А']);
    assert.equal(model.shift, 'off');
    controller.down(3, ...point('shift'), 100);
    controller.advance(500);
    assert.equal(model.shift, 'locked');
    controller.up(3, ...point('shift'), 520);
    assert.equal(model.shift, 'locked');
});

test('one-shot Shift affects only the first letter even when two thumbs overlap', () => {
    for (const releaseOrder of [[1, 2], [2, 1]]) {
        const { controller, events, point, model, refresh } = keyboard();
        model.press('shift');
        refresh();
        const first = point('А');
        const second = point('П');
        controller.down(1, ...first, 0);
        controller.down(2, ...second, 10);
        for (const pointerId of releaseOrder) {
            controller.up(pointerId, ...(pointerId === 1 ? first : second), 20);
        }
        assert.deepEqual(events, ['А', 'п']);
    }
});

test('changing language or symbol layers cancels old pointers even if the panel size is unchanged', () => {
    for (const change of [model => { model.language = 'en'; }, model => { model.layer = 'symbols'; }]) {
        const { controller, events, point, model, refresh } = keyboard();
        const position = point('а');
        controller.down(1, ...position, 0);
        change(model);
        refresh();
        controller.advance(1000);
        controller.up(1, ...position, 1010);
        assert.deepEqual(events, []);
        assert.equal(controller.pointers.length, 0);
    }
});
