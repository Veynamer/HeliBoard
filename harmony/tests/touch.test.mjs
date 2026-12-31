import assert from 'node:assert/strict';
import { test } from 'node:test';
import { KeyTouch } from '../entry/src/main/ets/core/KeyTouch.ts';
import { KeyboardOptions, keyboardHeight } from '../entry/src/main/ets/core/KeyboardOptions.ts';
import { EMOJI_CATEGORIES } from '../entry/src/main/ets/core/EmojiData.ts';
import { parseEmoji } from '../scripts/import-emoji.mjs';

test('a tap is committed once, and cancellation never commits a letter', () => {
    const touch = new KeyTouch();
    touch.begin(10);
    assert.equal(touch.release(), true);
    assert.equal(touch.release(), false);
    touch.begin(10);
    touch.cancel();
    assert.equal(touch.release(), false);
    assert.equal(touch.hold(), false);
});

test('long-press variants and repeated backspace do not produce an extra tap on release', () => {
    const touch = new KeyTouch();
    touch.begin(0);
    assert.equal(touch.hold(), true);
    assert.equal(touch.release(), false);
});

test('space dragging moves in bounded steps and suppresses inserting a space on release', () => {
    const touch = new KeyTouch();
    touch.begin(100);
    assert.equal(touch.moveSpace(110), 0);
    assert.equal(touch.moveSpace(137), 2);
    assert.equal(touch.moveSpace(118), -1);
    assert.equal(touch.hold(), false);
    assert.equal(touch.release(), false);
    touch.begin(5);
    assert.equal(touch.moveSpace(9), 0);
    assert.equal(touch.release(), true);
});

test('keyboard settings snapshots are independent and panel height respects screen size', () => {
    const options = new KeyboardOptions();
    const copy = options.copy();
    copy.numberRow = true;
    assert.equal(options.numberRow, false);
    assert.ok(keyboardHeight(1080, 2280, 3, copy) > keyboardHeight(1080, 2280, 3, options));
    copy.height = 999;
    assert.ok(keyboardHeight(1080, 1200, 3, copy) <= 1200 * 0.48 + 1);
    assert.ok(keyboardHeight(2280, 1080, 3, copy) <= 1080 * 0.65 + 1);
});

test('upstream emoji are imported with categories, skin tones and intact ZWJ sequences', () => {
    assert.equal(EMOJI_CATEGORIES.length, 9);
    assert.ok(EMOJI_CATEGORIES.flatMap(category => category.entries).length > 1000);
    const people = EMOJI_CATEGORIES.find(category => category.id === 'PEOPLE_AND_BODY');
    assert.ok(people.entries.find(entry => entry.text === '👋').variants.includes('👋🏽'));
    assert.deepEqual(parseEmoji('👩‍💻 👩🏻‍💻\n🇷🇺'), [
        { text: '👩‍💻', variants: ['👩🏻‍💻'] }, { text: '🇷🇺', variants: [] }
    ]);
});

test('compact keyboard geometry tracks phone width without stretching on tablets', () => {
    const options = new KeyboardOptions();
    const narrow = keyboardHeight(960, 2100, 3, options) / 3;
    const phone = keyboardHeight(1170, 2532, 3, options) / 3;
    const tablet = keyboardHeight(2400, 3200, 2, options) / 2;
    assert.ok(narrow < phone);
    assert.ok(phone >= 230 && phone <= 245);
    assert.ok(tablet <= 245);
    assert.ok(keyboardHeight(2532, 1170, 3, options) / 3 < narrow);
    const small = options.copy();
    small.height = 0.85;
    const large = options.copy();
    large.height = 1.25;
    assert.ok(keyboardHeight(1170, 2532, 3, small) < phone * 3);
    assert.ok(keyboardHeight(1170, 2532, 3, large) > phone * 3);
});

test('keyboard height reserves only the top controls, rows and gaps, not the removed bottom toolbar', () => {
    const options = new KeyboardOptions();
    const rowHeight = 42;
    const topControls = 28;
    const padding = 10;
    const gap = 8;
    for (const rows of [4, 5]) {
        options.numberRow = rows === 5;
        assert.equal(keyboardHeight(1170, 2532, 3, options) / 3, topControls + padding + rows * (rowHeight + gap));
    }
});
