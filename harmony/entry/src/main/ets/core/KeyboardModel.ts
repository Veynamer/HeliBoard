import { LANGUAGE_LAYOUTS } from './Layouts';
import type { LanguageLayout, LayoutKey } from './Layouts';

export interface KeyboardKey {
    value: string;
    label: string;
    alternatives: string[];
    weight: number;
    icon: string;
    hint: string;
}

export interface KeyboardCommand {
    kind: string;
    text: string;
}

export class KeyboardModel {
    language: string = 'ru';
    layer: string = 'letters';
    shift: string = 'off';
    enterLabel: string = '↵';
    numberRow: boolean = false;
    showHints: boolean = true;

    viewToken(): string {
        return this.language + ':' + this.layer + ':' + this.shift + ':' + this.enterLabel + ':' + this.numberRow + ':' + this.showHints;
    }

    reset(numeric: boolean = false): void {
        this.layer = numeric ? 'numbers' : 'letters';
        this.shift = 'off';
        this.enterLabel = '↵';
    }

    layout(): LanguageLayout {
        return LANGUAGE_LAYOUTS.find((layout: LanguageLayout) => layout.id === this.language) ?? LANGUAGE_LAYOUTS[0];
    }

    key(value: string, label: string = value, weight: number = 1, icon: string = ''): KeyboardKey {
        return { value: value, label: label, alternatives: value === '.' ? [',', '!', '?', ':', ';'] : [],
            weight: weight, icon: icon, hint: '' };
    }

    letterKey(key: LayoutKey): KeyboardKey {
        const uppercase = this.shift !== 'off';
        const text = uppercase ? key.text.toUpperCase() : key.text;
        const alternatives: string[] = [];
        key.alternatives.forEach((alternative: string) => {
            const value = uppercase ? alternative.toUpperCase() : alternative;
            if (value !== text && !alternatives.includes(value)) {
                alternatives.push(value);
            }
        });
        return {
            value: text,
            label: text,
            alternatives: alternatives,
            weight: 1,
            icon: '',
            hint: ''
        };
    }

    rows(): KeyboardKey[][] {
        let rows: KeyboardKey[][] = [];
        if (this.layer === 'letters') {
            rows = this.layout().rows.map((row: LayoutKey[]) => row.map((key: LayoutKey) => this.letterKey(key)));
            rows[0].forEach((key: KeyboardKey, index: number) => {
                if (!this.numberRow && index < 10) {
                    const digit = String((index + 1) % 10);
                    key.hint = this.showHints ? digit : '';
                    key.alternatives.push(digit);
                }
            });
            rows[2].unshift(this.key('shift', this.shift === 'locked' ? 'Caps Lock' : 'Shift', 1.35,
                this.shift === 'locked' ? 'caps' : 'shift'));
        } else {
            let characters: string[][];
            if (this.layer === 'numbers') {
                characters = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['+', '0', '.', '-', '*', '#']];
            } else if (this.layer === 'more') {
                characters = [['~', String.fromCharCode(96), '|', '•', '√', 'π', '÷', '×', '¶', '∆'],
                    ['£', '¢', '€', '¥', '₽', '^', '°', '=', '{', '}'],
                    [String.fromCharCode(92), '©', '®', '™', '✓', '[', ']', '<', '>']];
            } else {
                characters = [['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
                    ['@', '#', '$', '%', '&', '*', '-', '+', '(', ')'], ['.', ',', '!', '"', "'", ':', ';', '/', '?']];
            }
            rows = characters.map((row: string[]) => row.map((value: string) => this.key(value)));
            if (this.layer !== 'numbers') {
                rows[2].unshift(this.key('more', this.layer === 'more' ? '?123' : '=\<', 1.3));
            }
        }
        rows[2].push(this.key('backspace', 'Удалить', 1.35, 'backspace'));
        if (this.layer === 'letters' && this.numberRow) {
            rows.unshift(['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'].map((value: string) => this.key(value)));
        }
        rows.push([
            this.key('symbols', this.layer === 'letters' ? '123' : this.language === 'ru' ? 'АБВ' : 'ABC', 1.8),
            this.key(' ', this.language === 'ru' ? 'Пробел' : 'Space', 6.2),
            this.key('enter', this.enterLabel, 2, this.enterLabel === '↵' ? 'enter' : '')
        ]);
        return rows;
    }

    press(value: string): KeyboardCommand {
        if (value === 'shift') {
            this.shift = this.shift === 'off' ? 'once' : this.shift === 'once' ? 'locked' : 'off';
        } else if (value === 'language') {
            this.language = this.language === 'ru' ? 'en' : 'ru';
            this.shift = 'off';
        } else if (value === 'symbols') {
            this.layer = this.layer === 'letters' ? 'symbols' : 'letters';
        } else if (value === 'more') {
            this.layer = this.layer === 'more' ? 'symbols' : 'more';
        } else if (['backspace', 'enter', 'hide', 'cursor_left', 'cursor_right', 'cursor_up', 'cursor_down',
            'select_all', 'copy', 'cut', 'paste'].includes(value)) {
            return { kind: value, text: '' };
        } else {
            if (this.shift === 'once' && value.toUpperCase() !== value.toLowerCase()) {
                this.shift = 'off';
            }
            return { kind: 'insert', text: value };
        }
        return { kind: 'none', text: '' };
    }
}
