import { UIAbility } from '@kit.AbilityKit';
import type { Want } from '@kit.AbilityKit';
import type { window } from '@kit.ArkUI';

export default class SettingsAbility extends UIAbility {
    private initialTabs: Record<string, number> = { settingsTab: 0 };
    private tabStorage: LocalStorage = new LocalStorage(this.initialTabs);

    onNewWant(_want: Want): void {
        this.tabStorage.setOrCreate('settingsTab', 0);
    }

    onWindowStageCreate(windowStage: window.WindowStage): void {
        windowStage.loadContent('pages/Index', this.tabStorage).catch(() => {
            console.error('HeliBoard: could not open settings page');
        });
    }
}
