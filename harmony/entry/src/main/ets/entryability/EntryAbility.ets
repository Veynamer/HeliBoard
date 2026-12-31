import { UIAbility } from '@kit.AbilityKit';
import type { Want } from '@kit.AbilityKit';
import type { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
    private tabStorage: LocalStorage = new LocalStorage();

    onCreate(want: Want): void {
        this.selectSettings(want);
    }

    onNewWant(want: Want): void {
        this.selectSettings(want);
    }

    private selectSettings(want: Want): void {
        if (want.parameters?.['heliboard.openSettings'] === true) {
            this.tabStorage.setOrCreate('settingsTab', 0);
        }
    }

    onWindowStageCreate(windowStage: window.WindowStage): void {
        this.tabStorage.setOrCreate('settingsTab', 0);
        windowStage.loadContent('pages/Index', this.tabStorage).catch(() => {
            console.error('HeliBoard: could not open setup page');
        });
    }
}
