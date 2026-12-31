import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { INTERFACE_LANGUAGES } from '../core/InterfaceLanguages';
import type { InterfaceLanguage } from '../core/InterfaceLanguages';

class SettingsStore {
    options: KeyboardOptions = new KeyboardOptions();
    language: string = 'ru';
    interfaceLanguage: string = 'default';
    private storage: preferences.Preferences | undefined = undefined;
    private context: common.Context | undefined = undefined;
    private pending: Promise<void> = Promise.resolve();

    private enqueue(operation: () => Promise<void>): Promise<void> {
        const result = this.pending.then(operation);
        this.pending = result.catch(() => {});
        return result;
    }

    open(context: common.Context): Promise<void> {
        return this.enqueue(async () => {
            this.context = context;
            if (this.storage === undefined) {
                await this.load();
            }
        });
    }

    private async load(): Promise<void> {
        if (this.context === undefined) {
            throw new Error('Keyboard settings have not been opened');
        }
        this.storage = await preferences.getPreferences(this.context, { name: 'heliboard_settings' });
        this.read();
    }

    private async refresh(): Promise<void> {
        if (this.context === undefined) {
            throw new Error('Keyboard settings have not been opened');
        }
        this.storage = undefined;
        await preferences.removePreferencesFromCache(this.context, 'heliboard_settings');
        await this.load();
    }

    reload(context: common.Context): Promise<void> {
        return this.enqueue(async () => {
            this.context = context;
            await this.refresh();
        });
    }

    private read(): void {
        if (this.storage === undefined) {
            return;
        }
        const options = new KeyboardOptions();
        options.numberRow = this.storage.getSync('numberRow', false) as boolean;
        options.keyPreview = this.storage.getSync('keyPreview', true) as boolean;
        options.animations = this.storage.getSync('animations', true) as boolean;
        options.height = this.storage.getSync('height', 1) as number;
        options.showHints = this.storage.getSync('showHints', true) as boolean;
        options.longPressDelay = this.storage.getSync('longPressDelay', 400) as number;
        options.spaceSwipe = this.storage.getSync('spaceSwipe', true) as boolean;
        options.fontScale = this.storage.getSync('fontScale', 1) as number;
        this.options = options.normalized();
        this.language = this.storage.getSync('language', 'ru') === 'en' ? 'en' : 'ru';
        const language = this.storage.getSync('interfaceLanguage', 'default');
        this.interfaceLanguage = INTERFACE_LANGUAGES.some((item: InterfaceLanguage) => item.id === language) ?
            language as string : 'default';
    }

    private async write(change: (storage: preferences.Preferences) => void): Promise<void> {
        await this.refresh();
        const storage = this.storage!;
        try {
            change(storage);
            await storage.flush();
        } catch (failure) {
            await this.refresh().catch(() => { this.storage = undefined; });
            throw failure as Error;
        }
        this.read();
    }

    saveInterfaceLanguage(language: string): Promise<void> {
        if (!INTERFACE_LANGUAGES.some((item: InterfaceLanguage) => item.id === language)) {
            return Promise.reject(new Error('Unsupported interface language'));
        }
        return this.enqueue(() => this.write((storage: preferences.Preferences) => {
            storage.putSync('interfaceLanguage', language);
        }));
    }

    saveLanguage(language: string): Promise<void> {
        if (language !== 'ru' && language !== 'en') {
            return Promise.reject(new Error('Unsupported keyboard language'));
        }
        return this.enqueue(() => this.write((storage: preferences.Preferences) => {
            storage.putSync('language', language);
        }));
    }

    save(options: KeyboardOptions): Promise<void> {
        const snapshot = options.normalized();
        return this.enqueue(() => this.write((storage: preferences.Preferences) => {
            storage.putSync('numberRow', snapshot.numberRow);
            storage.putSync('keyPreview', snapshot.keyPreview);
            storage.putSync('animations', snapshot.animations);
            storage.putSync('height', snapshot.height);
            storage.putSync('showHints', snapshot.showHints);
            storage.putSync('longPressDelay', snapshot.longPressDelay);
            storage.putSync('spaceSwipe', snapshot.spaceSwipe);
            storage.putSync('fontScale', snapshot.fontScale);
        }));
    }
}

export const settingsStore: SettingsStore = new SettingsStore();
