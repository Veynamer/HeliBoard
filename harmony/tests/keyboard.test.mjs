import assert from 'node:assert/strict';
import { test } from 'node:test';
import { KeyboardModel } from '../entry/src/main/ets/core/KeyboardModel.ts';
import { LANGUAGE_LAYOUTS } from '../entry/src/main/ets/core/Layouts.ts';
import { parseLayout } from '../scripts/import-layouts.mjs';

test('Russian layout contains the whole alphabet, including long-press ё', () => {
    const layout = LANGUAGE_LAYOUTS.find(layout => layout.id === 'ru');
    const letters = layout.rows.flat().flatMap(key => [key.text, ...key.alternatives]).join('');
    for (const letter of 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя') {
        assert.ok(letters.includes(letter), letter);
    }
});

test('English uses upstream QWERTY and locale alternatives are merged without duplicates', () => {
    const layout = LANGUAGE_LAYOUTS.find(layout => layout.id === 'en');
    assert.equal(layout.rows[0].map(key => key.text).join(''), 'qwertyuiop');
    assert.ok(layout.rows[1][0].alternatives.includes('á'));
    assert.deepEqual(parseLayout('a ä\n\nb', '[popup_keys]\na ä á\n[labels]\nx: y'), [
        [{ text: 'a', alternatives: ['ä', 'á'] }], [{ text: 'b', alternatives: [] }]
    ]);
});

test('Shift is one-shot and applies to long-press letters too', () => {
    const model = new KeyboardModel();
    model.press('shift');
    const key = model.rows()[0].find(key => key.value === 'Е');
    assert.ok(key.alternatives.includes('Ё'));
    assert.deepEqual(model.press('Ё'), { kind: 'insert', text: 'Ё' });
    assert.equal(model.shift, 'off');
});

test('Caps Lock survives typing and a third Shift turns it off', () => {
    const model = new KeyboardModel();
    model.press('shift');
    model.press('shift');
    model.press('А');
    assert.equal(model.shift, 'locked');
    model.press('shift');
    assert.equal(model.shift, 'off');
});

test('language switching clears Shift but preserves a symbols layer', () => {
    const model = new KeyboardModel();
    model.press('shift');
    model.press('symbols');
    model.press('language');
    assert.equal(model.language, 'en');
    assert.equal(model.layer, 'symbols');
    assert.equal(model.shift, 'off');
    model.press('symbols');
    assert.equal(model.rows()[0][0].value, 'q');
});

test('symbol pages and numeric layout expose useful keys without empty rows', () => {
    const model = new KeyboardModel();
    for (const layer of ['letters', 'symbols', 'more', 'numbers']) {
        model.layer = layer;
        assert.ok(model.rows().every(row => row.length > 0));
        assert.ok(model.rows().flat().some(key => key.value === 'backspace'));
        assert.ok(model.rows().flat().some(key => key.value === 'enter'));
    }
    model.layer = 'more';
    assert.ok(model.rows().flat().some(key => key.value === String.fromCharCode(92)));
    assert.ok(model.rows().flat().some(key => key.value === String.fromCharCode(96)));
});

test('a new editor resets transient state and retains selected language', () => {
    const model = new KeyboardModel();
    model.press('language');
    model.press('shift');
    model.enterLabel = 'Поиск';
    model.reset(true);
    assert.equal(model.layer, 'numbers');
    assert.equal(model.shift, 'off');
    assert.equal(model.language, 'en');
    assert.equal(model.enterLabel, '↵');
    model.reset();
    assert.equal(model.layer, 'letters');
});

test('editing keys yield commands instead of inserting their names', () => {
    const model = new KeyboardModel();
    for (const value of ['backspace', 'enter', 'hide', 'cursor_left', 'cursor_right', 'cursor_up', 'cursor_down',
        'select_all', 'copy', 'cut', 'paste']) {
        assert.deepEqual(model.press(value), { kind: value, text: '' });
    }
    assert.deepEqual(model.press(' '), { kind: 'insert', text: ' ' });
});

test('ordinary typing keeps the visual token stable, but Shift and number row change it', () => {
    const model = new KeyboardModel();
    const token = model.viewToken();
    model.press('а');
    model.press('б');
    assert.equal(model.viewToken(), token);
    model.press('shift');
    assert.notEqual(model.viewToken(), token);
    model.reset();
    model.numberRow = true;
    assert.equal(model.rows().length, 5);
    assert.equal(model.rows()[0].map(key => key.value).join(''), '1234567890');
    assert.equal(model.rows()[1].length, 11);
});

test('reference bottom row keeps a wide accessible space between 123 and Return', () => {
    const model = new KeyboardModel();
    for (const language of ['ru', 'en']) {
        model.language = language;
        for (const layer of ['letters', 'symbols', 'more', 'numbers']) {
            model.layer = layer;
            const row = model.rows().at(-1);
            assert.deepEqual(row.map(key => key.value), ['symbols', ' ', 'enter']);
            assert.ok(row[1].weight > row[0].weight + row[2].weight);
            assert.ok(row[1].label.length > 0);
        }
    }
    model.layer = 'symbols';
    assert.ok(model.rows().flat().some(key => key.value === '.'));
    assert.ok(model.rows().flat().some(key => key.value === ','));
});

test('hiding symbol hints does not remove the long-press digits', () => {
    const model = new KeyboardModel();
    const token = model.viewToken();
    model.showHints = false;
    assert.notEqual(model.viewToken(), token);
    for (const language of ['ru', 'en']) {
        model.language = language;
        const row = model.rows()[0];
        assert.ok(row.every(key => key.hint === ''));
        assert.ok(row[0].alternatives.includes('1'));
        model.numberRow = true;
        assert.equal(model.rows()[1][0].alternatives.includes('1'), false);
        model.numberRow = false;
    }
});
