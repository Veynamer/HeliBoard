import { UIAbility } from '@kit.AbilityKit';
import type { Want } from '@kit.AbilityKit';
import type { window } from '@kit.ArkUI';

export default class SettingsAbility extends UIAbility {
    private tabStorage: LocalStorage = new LocalStorage({ settingsTab: 0 });

    onNewWant(_want: Want): void {
        this.tabStorage.setOrCreate('settingsTab', 0);
    }

    onWindowStageCreate(windowStage: window.WindowStage): void {
        windowStage.loadContent('pages/Index', this.tabStorage).catch(() => {
            console.error('HeliBoard: could not open settings page');
        });
    }
}
