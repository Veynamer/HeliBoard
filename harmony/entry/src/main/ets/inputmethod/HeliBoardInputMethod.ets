import { InputMethodExtensionAbility } from '@kit.IMEKit';
import { keyboardService } from './KeyboardService';

export default class HeliBoardInputMethod extends InputMethodExtensionAbility {
    onCreate(): void {
        keyboardService.start(this.context);
    }

    onDestroy(): void {
        keyboardService.stop().catch(() => {
            console.error('HeliBoard: could not release keyboard panel');
        });
    }
}
