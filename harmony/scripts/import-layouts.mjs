import { readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const upstream = new URL('../../app/src/main/assets/', import.meta.url);
const output = new URL('../entry/src/main/ets/core/Layouts.ts', import.meta.url);

export function parseLayout(text, localeText) {
    const popupSection = localeText.split('[popup_keys]')[1]?.split(/\n\[/)[0] ?? '';
    const localePopups = new Map(popupSection.trim().split(/\r?\n/).filter(Boolean).map(line => {
        const [key, ...popups] = line.trim().split(/\s+/);
        return [key, popups];
    }));
    return text.trim().split(/\r?\n\s*\r?\n/).map(row => row.split(/\r?\n/).map(line => {
        const [text, ...popups] = line.trim().split(/\s+/);
        return { text, alternatives: [...new Set([...popups, ...(localePopups.get(text) ?? [])])].filter(value => value !== text) };
    }));
}

export async function generateLayouts() {
    const layouts = [];
    for (const [id, label, filename] of [['en', 'English', 'qwerty'], ['ru', 'Русский', 'russian']]) {
        const text = await readFile(new URL(`layouts/main/${filename}.txt`, upstream), 'utf8');
        const localeFile = id === 'en' ? 'more_popups_all' : id;
        const locale = await readFile(new URL(`locale_key_texts/${localeFile}.txt`, upstream), 'utf8');
        layouts.push({ id, label, rows: parseLayout(text, locale) });
    }
    return `export interface LayoutKey {\n    text: string;\n    alternatives: string[];\n}\n\n` +
        `export interface LanguageLayout {\n    id: string;\n    label: string;\n    rows: LayoutKey[][];\n}\n\n` +
        `export const LANGUAGE_LAYOUTS: LanguageLayout[] = ${JSON.stringify(layouts, null, 4)};\n`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
    const generated = await generateLayouts();
    if (process.argv.includes('--check')) {
        if (await readFile(output, 'utf8') !== generated) {
            throw new Error('Layouts.ts is out of date. Run node scripts/import-layouts.mjs from harmony/.');
        }
    } else {
        await writeFile(output, generated);
    }
}
