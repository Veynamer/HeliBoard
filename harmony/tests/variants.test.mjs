import assert from 'node:assert/strict';
import { test } from 'node:test';
import { variantPanel, variantIndex } from '../entry/src/main/ets/core/VariantPicker.ts';
import { KeyboardModel } from '../entry/src/main/ets/core/KeyboardModel.ts';
import { KeyTouch } from '../entry/src/main/ets/core/KeyTouch.ts';

test('variant popups remain within the keyboard at both edges, including multi-row palettes', () => {
    for (const panelWidth of [240, 320, 390, 800]) {
        for (const keyLeft of [4, panelWidth / 2, panelWidth - 36]) {
            for (const count of [1, 6, 14, 30]) {
                const panel = variantPanel(count, keyLeft, 32, panelWidth);
                assert.ok(keyLeft + panel.left >= 4);
                assert.ok(keyLeft + panel.left + panel.width <= panelWidth - 4);
                assert.ok(panel.top + panel.height < 0);
                assert.ok(panel.columns <= 8);
                assert.ok(panel.height >= Math.ceil(count / panel.columns) * 40);
            }
        }
    }
});

test('sliding reaches every variant and moving away cancels the selection', () => {
    for (const count of [1, 6, 14, 30]) {
        const panel = variantPanel(count, 280, 32, 320);
        for (let index = 0; index < count; index++) {
            const x = panel.left + 4 + (index % panel.columns + 0.5) * panel.cellWidth;
            const y = panel.top + 4 + (Math.floor(index / panel.columns) + 0.5) * 40;
            assert.equal(variantIndex(x, y, 40, count, panel), index);
        }
        assert.equal(variantIndex(panel.left - 30, -20, 40, count, panel), -1);
        assert.equal(variantIndex(panel.left + 10, panel.top - 30, 40, count, panel), -1);
        assert.equal(variantIndex(panel.left + 10, 80, 40, count, panel), -1);
    }
});

test('first-row and large multi-row popups stay within the input window without extra padding', () => {
    for (const keyTop of [34, 82, 130, 178]) {
        for (const count of [1, 14, 30]) {
            const panel = variantPanel(count, 4, 32, 320, keyTop, 272);
            assert.ok(keyTop + panel.top >= 4);
            assert.ok(keyTop + panel.top + panel.height <= 268);
            for (let index = 0; index < count; index++) {
                const x = panel.left + 4 + (index % panel.columns + 0.5) * panel.cellWidth;
                const y = panel.top + 4 + (Math.floor(index / panel.columns) + 0.5) * 40;
                assert.equal(variantIndex(x, y, 40, count, panel), index);
            }
        }
    }
});

test('releasing after a variant hold never also inserts the base letter', () => {
    const touch = new KeyTouch();
    const model = new KeyboardModel();
    const key = model.rows()[0].find(key => key.value === 'е');
    touch.begin(10);
    assert.equal(touch.hold(), true);
    assert.deepEqual(model.press(key.alternatives[0]), { kind: 'insert', text: 'ё' });
    assert.equal(touch.release(), false);
    assert.equal(touch.release(), false);
});

test('English imports the full upstream variant sets and Shift applies to all of them', () => {
    const model = new KeyboardModel();
    model.press('language');
    assert.ok(model.rows()[0].find(key => key.value === 'e').alternatives.includes('ệ'));
    assert.ok(model.rows()[1].find(key => key.value === 'a').alternatives.length >= 20);
    assert.ok(model.rows()[1].find(key => key.value === 'j').alternatives.includes('ĵ'));
    for (const row of model.rows()) {
        for (const key of row) {
            assert.equal(new Set(key.alternatives).size, key.alternatives.length);
            assert.ok(!key.alternatives.includes(key.value));
        }
    }
    model.press('shift');
    assert.ok(model.rows()[0].find(key => key.value === 'E').alternatives.includes('Ệ'));
});
