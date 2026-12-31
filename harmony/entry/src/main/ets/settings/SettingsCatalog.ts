import { KeyboardOptions } from '../core/KeyboardOptions';

export type SettingsRoute = 'languages' | 'preferences' | 'appearance' | 'advanced';
export type SettingKind = 'toggle' | 'slider';

export interface SettingsCategory {
    route: SettingsRoute;
    title: string;
    icon: string;
}

export interface SettingDefinition {
    id: string;
    title: string;
    section: string;
    route: SettingsRoute;
    kind: SettingKind;
    minimum: number;
    maximum: number;
    step: number;
}

export const SETTINGS_CATEGORIES: SettingsCategory[] = [
    { route: 'languages', title: 'languages_layouts', icon: 'globe' },
    { route: 'preferences', title: 'preferences', icon: 'keyboard' },
    { route: 'appearance', title: 'appearance', icon: 'appearance' },
    { route: 'advanced', title: 'advanced', icon: 'settings' }
];

export const SETTINGS_CATALOG: SettingDefinition[] = [
    { id: 'showHints', title: 'show_hints', section: 'input', route: 'preferences',
        kind: 'toggle', minimum: 0, maximum: 1, step: 1 },
    { id: 'keyPreview', title: 'key_preview', section: 'input', route: 'preferences',
        kind: 'toggle', minimum: 0, maximum: 1, step: 1 },
    { id: 'numberRow', title: 'number_row', section: 'additional_keys', route: 'preferences',
        kind: 'toggle', minimum: 0, maximum: 1, step: 1 },
    { id: 'spaceSwipe', title: 'space_swipe', section: 'gestures', route: 'preferences',
        kind: 'toggle', minimum: 0, maximum: 1, step: 1 },
    { id: 'height', title: 'keyboard_height', section: 'keyboard_size', route: 'appearance',
        kind: 'slider', minimum: 85, maximum: 125, step: 5 },
    { id: 'fontScale', title: 'font_size', section: 'keyboard_size', route: 'appearance',
        kind: 'slider', minimum: 85, maximum: 120, step: 5 },
    { id: 'animations', title: 'key_animations', section: 'key_feedback', route: 'appearance',
        kind: 'toggle', minimum: 0, maximum: 1, step: 1 },
    { id: 'longPressDelay', title: 'long_press_delay', section: 'keypress', route: 'advanced',
        kind: 'slider', minimum: 200, maximum: 1000, step: 50 }
];

export function categoryTitle(route: string): string {
    return SETTINGS_CATEGORIES.find((category: SettingsCategory) => category.route === route)?.title ?? 'settings';
}

export function settingSections(route: string): string[] {
    const sections: string[] = [];
    SETTINGS_CATALOG.forEach((setting: SettingDefinition) => {
        if (setting.route === route && !sections.includes(setting.section)) {
            sections.push(setting.section);
        }
    });
    return sections;
}

export function settingValue(options: KeyboardOptions, id: string): number {
    switch (id) {
        case 'showHints': return Number(options.showHints);
        case 'keyPreview': return Number(options.keyPreview);
        case 'numberRow': return Number(options.numberRow);
        case 'spaceSwipe': return Number(options.spaceSwipe);
        case 'animations': return Number(options.animations);
        case 'height': return options.height * 100;
        case 'fontScale': return options.fontScale * 100;
        case 'longPressDelay': return options.longPressDelay;
        default: throw new Error('Unknown keyboard setting: ' + id);
    }
}

export function changeSetting(options: KeyboardOptions, id: string, value: number): KeyboardOptions {
    const definition = SETTINGS_CATALOG.find((setting: SettingDefinition) => setting.id === id);
    if (definition === undefined || !Number.isFinite(value)) {
        throw new Error('Invalid keyboard setting: ' + id);
    }
    const bounded = Math.max(definition.minimum, Math.min(definition.maximum, value));
    const stepped = definition.minimum + Math.round((bounded - definition.minimum) / definition.step) * definition.step;
    const updated = options.copy();
    switch (id) {
        case 'showHints': updated.showHints = stepped === 1; break;
        case 'keyPreview': updated.keyPreview = stepped === 1; break;
        case 'numberRow': updated.numberRow = stepped === 1; break;
        case 'spaceSwipe': updated.spaceSwipe = stepped === 1; break;
        case 'animations': updated.animations = stepped === 1; break;
        case 'height': updated.height = stepped / 100; break;
        case 'fontScale': updated.fontScale = stepped / 100; break;
        case 'longPressDelay': updated.longPressDelay = stepped; break;
    }
    return updated.normalized();
}

function searchText(value: string): string {
    return value.normalize('NFKD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase().replace(/ё/g, 'е');
}

export function searchSettings(query: string, translate: (key: string) => string): SettingDefinition[] {
    const words = searchText(query.slice(0, 200)).trim().split(/\s+/).filter((word: string) => word.length > 0);
    if (words.length === 0) {
        return [];
    }
    return SETTINGS_CATALOG.filter((setting: SettingDefinition) => {
        const text = searchText(translate(setting.title) + ' ' + translate(setting.section) + ' ' +
            translate(categoryTitle(setting.route)));
        return words.every((word: string) => text.includes(word));
    });
}

export function searchLanguageSettings(query: string, translate: (key: string) => string): boolean {
    const words = searchText(query.slice(0, 200)).trim().split(/\s+/).filter((word: string) => word.length > 0);
    const text = searchText(['languages_layouts', 'keyboard_languages', 'interface_language',
        'language_russian', 'language_english'].map((key: string) => translate(key)).join(' '));
    return words.length > 0 && words.every((word: string) => text.includes(word));
}
