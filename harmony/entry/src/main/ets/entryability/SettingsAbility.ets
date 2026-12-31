import { UIAbility } from '@kit.AbilityKit';
import type { window } from '@kit.ArkUI';

export default class SettingsAbility extends UIAbility {
    onWindowStageCreate(windowStage: window.WindowStage): void {
        windowStage.loadContent('pages/Settings').catch(() => {
            console.error('HeliBoard: could not load settings window');
        });
    }
}
