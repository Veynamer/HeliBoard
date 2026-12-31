import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { KeyboardOptions } from '../core/KeyboardOptions';

class SettingsStore {
    options: KeyboardOptions = new KeyboardOptions();
    language: string = 'ru';
    interfaceLanguage: string = 'default';
    private storage: preferences.Preferences | undefined = undefined;
    private opening: Promise<void> | undefined = undefined;
    private refreshing: Promise<void> = Promise.resolve();

    open(context: common.Context): Promise<void> {
        if (this.opening === undefined) {
            this.opening = this.load(context).catch(() => {
                this.opening = undefined;
                throw new Error('Could not load keyboard settings');
            });
        }
        return this.opening;
    }

    private async load(context: common.Context): Promise<void> {
        this.storage = await preferences.getPreferences(context, { name: 'heliboard_settings' });
        this.read();
    }

    async reload(context: common.Context): Promise<void> {
        const refresh = this.refreshing.then(async () => {
            await this.open(context);
            this.storage = undefined;
            await preferences.removePreferencesFromCache(context, 'heliboard_settings');
            await this.load(context);
        });
        this.refreshing = refresh.catch(() => {});
        await refresh;
    }

    private read(): void {
        if (this.storage === undefined) {
            return;
        }
        const options = new KeyboardOptions();
        options.numberRow = this.storage.getSync('numberRow', false) as boolean;
        options.keyPreview = this.storage.getSync('keyPreview', true) as boolean;
        options.animations = this.storage.getSync('animations', true) as boolean;
        options.height = Math.max(0.85, Math.min(1.25, this.storage.getSync('height', 1) as number));
        options.showHints = this.storage.getSync('showHints', true) as boolean;
        options.longPressDelay = this.storage.getSync('longPressDelay', 400) as number;
        options.spaceSwipe = this.storage.getSync('spaceSwipe', true) as boolean;
        options.fontScale = this.storage.getSync('fontScale', 1) as number;
        this.options = options.normalized();
        this.language = this.storage.getSync('language', 'ru') === 'en' ? 'en' : 'ru';
        this.interfaceLanguage = this.storage.getSync('interfaceLanguage', 'default') as string;
    }

    async saveInterfaceLanguage(language: string): Promise<void> {
        await this.refreshing;
        if (this.storage !== undefined) {
            this.storage.putSync('interfaceLanguage', language);
            await this.storage.flush();
        }
        this.interfaceLanguage = language;
    }

    async saveLanguage(language: string): Promise<void> {
        await this.refreshing;
        this.language = language;
        if (this.storage !== undefined) {
            this.storage.putSync('language', language);
            await this.storage.flush();
        }
    }

    async save(options: KeyboardOptions): Promise<void> {
        options = options.normalized();
        await this.refreshing;
        this.options = options.copy();
        if (this.storage !== undefined) {
            this.storage.putSync('numberRow', options.numberRow);
            this.storage.putSync('keyPreview', options.keyPreview);
            this.storage.putSync('animations', options.animations);
            this.storage.putSync('height', options.height);
            this.storage.putSync('showHints', options.showHints);
            this.storage.putSync('longPressDelay', options.longPressDelay);
            this.storage.putSync('spaceSwipe', options.spaceSwipe);
            this.storage.putSync('fontScale', options.fontScale);
            await this.storage.flush();
        }
    }
}

export const settingsStore: SettingsStore = new SettingsStore();
