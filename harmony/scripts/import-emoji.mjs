import { readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const output = new URL('../entry/src/main/ets/core/EmojiData.ts', import.meta.url);
const categories = [
    ['SMILEYS_AND_EMOTION', 'Лица', '😀'], ['PEOPLE_AND_BODY', 'Люди', '👋'],
    ['ANIMALS_AND_NATURE', 'Природа', '🐻'], ['FOOD_AND_DRINK', 'Еда', '🍎'],
    ['TRAVEL_AND_PLACES', 'Места', '🚀'], ['ACTIVITIES', 'Занятия', '⚽'],
    ['OBJECTS', 'Предметы', '💡'], ['SYMBOLS', 'Символы', '❤️'], ['FLAGS', 'Флаги', '🏳️']
];

export function parseEmoji(text) {
    return text.trim().split(/\r?\n/).filter(line => line.trim()).map(line => {
        const [text, ...variants] = line.trim().split(/\s+/);
        return { text, variants };
    });
}

export async function generateEmoji() {
    const result = [];
    for (const [id, label, icon] of categories) {
        const text = await readFile(new URL('../../app/src/main/assets/emoji/' + id + '.txt', import.meta.url), 'utf8');
        result.push({ id, label, icon, entries: parseEmoji(text) });
    }
    return 'export interface EmojiEntry {\n    text: string;\n    variants: string[];\n}\n\n' +
        'export interface EmojiCategory {\n    id: string;\n    label: string;\n    icon: string;\n    entries: EmojiEntry[];\n}\n\n' +
        'export const EMOJI_CATEGORIES: EmojiCategory[] = ' + JSON.stringify(result) + ';\n';
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
    const generated = await generateEmoji();
    if (process.argv.includes('--check')) {
        if (await readFile(output, 'utf8') !== generated) {
            throw new Error('EmojiData.ts is out of date. Run node scripts/import-emoji.mjs.');
        }
    } else {
        await writeFile(output, generated);
    }
}
