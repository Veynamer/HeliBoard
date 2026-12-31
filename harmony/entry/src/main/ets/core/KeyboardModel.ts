import { LANGUAGE_LAYOUTS } from './Layouts';
import type { LanguageLayout, LayoutKey } from './Layouts';

export interface KeyboardKey {
    value: string;
    label: string;
    alternatives: string[];
    weight: number;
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

    reset(numeric: boolean = false): void {
        this.layer = numeric ? 'numbers' : 'letters';
        this.shift = 'off';
        this.enterLabel = '↵';
    }

    layout(): LanguageLayout {
        return LANGUAGE_LAYOUTS.find((layout: LanguageLayout) => layout.id === this.language) ?? LANGUAGE_LAYOUTS[0];
    }

    key(value: string, label: string = value, weight: number = 1): KeyboardKey {
        return { value: value, label: label, alternatives: [], weight: weight };
    }

    letterKey(key: LayoutKey): KeyboardKey {
        const uppercase = this.shift !== 'off';
        const text = uppercase ? key.text.toUpperCase() : key.text;
        return {
            value: text,
            label: text,
            alternatives: key.alternatives.map((alternative: string) => uppercase ? alternative.toUpperCase() : alternative),
            weight: 1
        };
    }

    rows(): KeyboardKey[][] {
        let rows: KeyboardKey[][] = [];
        if (this.layer === 'letters') {
            rows = this.layout().rows.map((row: LayoutKey[]) => row.map((key: LayoutKey) => this.letterKey(key)));
            rows[2].unshift(this.key('shift', this.shift === 'locked' ? '⇪' : '⇧', 1.3));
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
                    ['@', '#', '$', '%', '&', '*', '-', '+', '(', ')'], ['!', '"', "'", ':', ';', '/', '?']];
            }
            rows = characters.map((row: string[]) => row.map((value: string) => this.key(value)));
            if (this.layer !== 'numbers') {
                rows[2].unshift(this.key('more', this.layer === 'more' ? '?123' : '=\<', 1.3));
            }
        }
        rows[2].push(this.key('backspace', '⌫', 1.3));
        rows.push([
            this.key('symbols', this.layer === 'letters' ? '?123' : 'ABC', 1.5),
            this.key('language', this.language.toUpperCase(), 1.2),
            this.key(',', ','),
            this.key(' ', this.layout().label, 4),
            this.key('.', '.'),
            this.key('enter', this.enterLabel, 1.5)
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
        } else if (value === 'backspace' || value === 'enter' || value === 'hide') {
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
