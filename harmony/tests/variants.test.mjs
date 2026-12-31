import assert from 'node:assert/strict';
import { test } from 'node:test';
import { variantPanel, variantIndex } from '../entry/src/main/ets/core/VariantPicker.ts';
import { KeyboardModel } from '../entry/src/main/ets/core/KeyboardModel.ts';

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
        for (const cell of panel.cells) {
            const x = panel.left + cell.left + panel.cellWidth / 2;
            const y = panel.top + cell.top + 20;
            assert.equal(variantIndex(x, y, 40, count, panel), cell.index);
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
            for (const cell of panel.cells) {
                const x = panel.left + cell.left + panel.cellWidth / 2;
                const y = panel.top + cell.top + 20;
                assert.equal(variantIndex(x, y, 40, count, panel), cell.index);
            }
        }
    }
});

test('the default variant stays over the held column, with later rows growing upward', () => {
    for (const keyLeft of [0, 120, 288]) {
        const panel = variantPanel(23, keyLeft, 32, 320);
        const first = panel.cells[0];
        assert.ok(Math.abs(panel.left + first.left + panel.cellWidth / 2 - 16) <= 16);
        assert.equal(first.top, panel.height - 44);
        assert.ok(panel.cells[panel.columns].top < first.top);
        assert.equal(new Set(panel.cells.map(cell => cell.left + ':' + cell.top)).size, 23);
    }
});

test('default popup cells align with the parent center, including even column counts', () => {
    for (const panelWidth of [320, 352, 390]) {
        for (const keyLeft of [24, 80, 120, panelWidth - 56]) {
            for (const count of [2, 4, 6, 8, 14, 23]) {
                const panel = variantPanel(count, keyLeft, 32, panelWidth);
                const cell = panel.cells[0];
                const center = panel.left + cell.left + panel.cellWidth / 2;
                assert.ok(Math.abs(center - 16) < 0.000001, panelWidth + ':' + keyLeft + ':' + count);
                for (const horizontal of [12, 16, 20]) {
                    assert.equal(variantIndex(horizontal, 20, 40, count, panel), 0);
                }
            }
        }
    }
});

test('an empty corner far from real cells cancels instead of selecting the final variant', () => {
    const panel = variantPanel(17, 130, 32, 390);
    assert.equal(panel.columns, 6);
    const occupied = new Set(panel.cells.filter(cell => cell.top === 4).map(cell => cell.left));
    const empty = Array.from({ length: panel.columns }, (_, column) => 4 + column * panel.cellWidth)
        .find(left => !occupied.has(left));
    assert.notEqual(empty, undefined);
    assert.equal(variantIndex(panel.left + empty + panel.cellWidth / 2, panel.top - 23, 40, 17, panel), -1);
});

test('landscape popups fit the input window and every cell remains selectable', () => {
    for (const panelHeight of [120, 160, 200]) {
        const panel = variantPanel(30, 120, 32, 320, 36, panelHeight);
        assert.ok(36 + panel.top >= 4);
        assert.ok(36 + panel.top + panel.height <= panelHeight - 4);
        for (const cell of panel.cells) {
            assert.equal(variantIndex(panel.left + cell.left + panel.cellWidth / 2,
                panel.top + cell.top + panel.cellHeight / 2, 28, 30, panel), cell.index);
        }
    }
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
