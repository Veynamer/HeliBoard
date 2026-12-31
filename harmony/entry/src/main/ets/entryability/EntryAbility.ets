import { UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
    onCreate(want: Want): void {
        this.selectSettings(want);
    }

    onNewWant(want: Want): void {
        this.selectSettings(want);
    }

    private selectSettings(want: Want): void {
        if (want.parameters?.['heliboard.openSettings'] === true) {
            AppStorage.setOrCreate('settingsTab', 0);
        }
    }

    onWindowStageCreate(windowStage: window.WindowStage): void {
        windowStage.loadContent('pages/Index').catch(() => {
            console.error('HeliBoard: could not open setup page');
        });
    }
}
