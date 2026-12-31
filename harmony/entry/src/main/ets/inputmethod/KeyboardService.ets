import { inputMethod, inputMethodEngine } from '@kit.IMEKit';
import type { InputMethodExtensionContext, InputMethodSubtype } from '@kit.IMEKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import { display } from '@kit.ArkUI';
import { KeyboardModel } from '../core/KeyboardModel';
import type { KeyboardCommand } from '../core/KeyboardModel';
import { SessionQueue } from '../core/SessionQueue';
import { KeyboardOptions, keyboardHeight } from '../core/KeyboardOptions';
import { APP_BUNDLE } from '../core/AppInfo';
import { settingsStore } from '../settings/SettingsStore';

class KeyboardService {
    model: KeyboardModel = new KeyboardModel();
    private engine: inputMethodEngine.InputMethodAbility | undefined = undefined;
    private panel: inputMethodEngine.Panel | undefined = undefined;
    private client: inputMethodEngine.InputClient | undefined = undefined;
    private controller: inputMethodEngine.KeyboardController | undefined = undefined;
    private enterType: number = inputMethodEngine.ENTER_KEY_TYPE_UNSPECIFIED;
    private session: number = 0;
    private lifecycle: number = 0;
    private queue: SessionQueue = new SessionQueue();
    private panelReady: Promise<void> = Promise.resolve();
    private editorReady: Promise<void> = Promise.resolve();
    private optionsReady: Promise<void> = Promise.resolve();
    private sensitive: boolean = true;
    private context: InputMethodExtensionContext | undefined = undefined;
    private subtypeLanguage: string | undefined = undefined;

    private onSubtype = (subtype: InputMethodSubtype): void => {
        const language = subtype.id === 'heliboard_en' ? 'en' : subtype.id === 'heliboard_ru_en' ? 'ru' : '';
        if (language.length === 0) {
            return;
        }
        this.subtypeLanguage = language;
        this.model.language = language;
        this.model.shift = 'off';
        this.notify();
        this.optionsReady.then(() => settingsStore.saveLanguage(language)).catch(() => this.reportError());
    };

    private onInputStart = (controller: inputMethodEngine.KeyboardController, client: inputMethodEngine.InputClient): void => {
        this.endSession();
        this.client = client;
        this.controller = controller;
        const session = this.session;
        AppStorage.setOrCreate('keyboardError', '');
        this.editorReady = this.optionsReady.then(async () => {
            if (this.context !== undefined) {
                await settingsStore.reload(this.context);
            }
            if (this.session === session) {
                this.model.numberRow = settingsStore.options.numberRow;
                this.model.showHints = settingsStore.options.showHints;
                this.model.language = settingsStore.language;
                await this.readEditor(client, session);
            }
        });
        Promise.all([this.panelReady, this.editorReady]).then(async () => {
            if (this.session === session && this.panel !== undefined) {
                await this.resize();
                await this.panel.show();
            }
        }).catch(() => this.reportError());
    };

    private onInputStop = (): void => {
        this.endSession();
        this.panel?.hide().catch(() => this.reportError());
    };

    private onDisplayChange = (): void => {
        this.panelReady.then(() => this.resize()).catch(() => this.reportError());
    };

    start(context: InputMethodExtensionContext): void {
        this.context = context;
        const engine = inputMethodEngine.getInputMethodAbility();
        this.engine = engine;
        const lifecycle = ++this.lifecycle;
        this.optionsReady = settingsStore.open(context).then(() => {
            this.model.numberRow = settingsStore.options.numberRow;
            this.model.showHints = settingsStore.options.showHints;
            this.model.language = this.subtypeLanguage ?? settingsStore.language;
            this.notify();
        }).catch(() => this.reportError());
        engine.on('inputStart', this.onInputStart);
        engine.on('inputStop', this.onInputStop);
        engine.on('setSubtype', this.onSubtype);
        display.on('change', this.onDisplayChange);
        this.panelReady = this.createPanel(engine, context, lifecycle);
        this.panelReady.catch(() => this.reportError());
    }

    async stop(): Promise<void> {
        this.lifecycle += 1;
        this.endSession();
        this.engine?.off('inputStart', this.onInputStart);
        this.engine?.off('inputStop', this.onInputStop);
        this.engine?.off('setSubtype', this.onSubtype);
        display.off('change', this.onDisplayChange);
        const panel = this.panel;
        this.panel = undefined;
        if (panel !== undefined && this.engine !== undefined) {
            await this.engine.destroyPanel(panel);
        }
        this.engine = undefined;
        this.context = undefined;
        this.subtypeLanguage = undefined;
    }

    private async createPanel(engine: inputMethodEngine.InputMethodAbility,
        context: InputMethodExtensionContext, lifecycle: number): Promise<void> {
        const panel = await engine.createPanel(context, {
            type: inputMethodEngine.PanelType.SOFT_KEYBOARD,
            flag: inputMethodEngine.PanelFlag.FLG_FIXED
        });
        if (this.lifecycle !== lifecycle) {
            await engine.destroyPanel(panel);
            return;
        }
        this.panel = panel;
        await this.resize();
        if (this.lifecycle === lifecycle) {
            await panel.setUiContent('pages/Keyboard');
        }
    }

    private async resize(): Promise<void> {
        const screen = display.getDefaultDisplaySync();
        const height = keyboardHeight(screen.width, screen.height, screen.densityPixels, settingsStore.options);
        if (this.panel !== undefined) {
            await this.panel.resize(screen.width, height);
        }
    }

    private async readEditor(client: inputMethodEngine.InputClient, session: number): Promise<void> {
        try {
            const editor = await client.getEditorAttribute();
            if (this.session !== session || editor === null) {
                return;
            }
            const numeric = editor.inputPattern === inputMethodEngine.PATTERN_NUMBER ||
                editor.inputPattern === inputMethodEngine.PATTERN_PHONE ||
                editor.inputPattern === inputMethodEngine.PATTERN_PASSWORD_NUMBER;
            this.model.reset(numeric);
            this.sensitive = editor.inputPattern === inputMethodEngine.PATTERN_PASSWORD ||
                editor.inputPattern === inputMethodEngine.PATTERN_PASSWORD_NUMBER ||
                editor.inputPattern === inputMethodEngine.PATTERN_PASSWORD_SCREEN_LOCK;
            AppStorage.setOrCreate('sensitiveEditor', this.sensitive);
            this.enterType = editor.enterKeyType;
            switch (editor.enterKeyType) {
                case inputMethodEngine.ENTER_KEY_TYPE_SEARCH: this.model.enterLabel = this.text($r('app.string.search')); break;
                case inputMethodEngine.ENTER_KEY_TYPE_SEND: this.model.enterLabel = this.text($r('app.string.send')); break;
                case inputMethodEngine.ENTER_KEY_TYPE_DONE: this.model.enterLabel = this.text($r('app.string.done')); break;
                case inputMethodEngine.ENTER_KEY_TYPE_NEXT: this.model.enterLabel = this.text($r('app.string.next')); break;
                case inputMethodEngine.ENTER_KEY_TYPE_GO: this.model.enterLabel = '→'; break;
            }
            this.notify();
        } catch {
            if (this.session === session) {
                this.reportError();
            }
        }
    }

    press(value: string): void {
        if (value === 'language') {
            this.selectLanguage(this.model.language === 'ru' ? 'en' : 'ru');
            return;
        }
        if (this.sensitive && ['select_all', 'copy', 'cut'].includes(value)) {
            return;
        }
        const before = this.model.viewToken();
        const command = this.model.press(value);
        if (before !== this.model.viewToken()) {
            this.notify();
        }
        if (command.kind === 'none') {
            return;
        }
        const client = this.client;
        const controller = this.controller;
        const session = this.session;
        const editorReady = this.editorReady;
        this.queue.enqueue(async () => {
            await editorReady;
            if (session === this.session && client !== undefined) {
                await this.execute(command, client, controller);
            }
        }, () => this.reportError());
    }

    lockShift(): void {
        this.model.shift = 'locked';
        this.notify();
    }

    selectLanguage(language: string): void {
        if (language !== 'ru' && language !== 'en') {
            return;
        }
        this.subtypeLanguage = language;
        this.model.language = language;
        this.model.shift = 'off';
        this.notify();
        settingsStore.saveLanguage(language).catch(() => this.reportError());
        this.synchronizeSubtype();
    }

    private synchronizeSubtype(): void {
        const context = this.context;
        if (context === undefined) {
            return;
        }
        const language = this.model.language;
        inputMethod.switchCurrentInputMethodSubtype({
            name: APP_BUNDLE,
            id: language === 'en' ? 'heliboard_en' : 'heliboard_ru_en',
            locale: language === 'en' ? 'en-US' : 'ru-RU',
            language: language
        }).catch(() => {
            AppStorage.setOrCreate('keyboardError', 'error_subtype');
        });
    }

    async openSettings(): Promise<void> {
        const context = this.context;
        if (context === undefined) {
            AppStorage.setOrCreate('keyboardError', 'error_open_settings');
            return;
        }
        AppStorage.setOrCreate('keyboardError', '');
        AppStorage.setOrCreate('settingsLaunchCode', '');
        try {
            console.info('HeliBoard: requesting settings window');
            await context.startAbility({
                bundleName: APP_BUNDLE,
                moduleName: 'entry',
                abilityName: 'SettingsAbility'
            });
        } catch (failure) {
            const error = failure as BusinessError;
            const code = error.code === undefined ? 'API' : String(error.code);
            console.error('HeliBoard: settings launch failed, code=' + code + ', message=' + error.message);
            AppStorage.setOrCreate('settingsLaunchCode', code);
            AppStorage.setOrCreate('keyboardError', 'error_open_settings');
            return;
        }
        console.info('HeliBoard: settings launch accepted');
        try {
            await this.controller?.hide();
            await this.panel?.hide();
        } catch {
            console.error('HeliBoard: could not hide keyboard after opening settings');
        }
    }

    private text(resource: Resource): string {
        return this.context!.resourceManager.getStringSync(resource.id);
    }

    updateOptions(options: KeyboardOptions): void {
        settingsStore.save(options).then(async () => {
            this.model.numberRow = settingsStore.options.numberRow;
            this.model.showHints = settingsStore.options.showHints;
            this.notify();
            await this.resize();
        }).catch(() => this.reportError());
    }

    private async execute(command: KeyboardCommand, client: inputMethodEngine.InputClient,
        controller: inputMethodEngine.KeyboardController | undefined): Promise<void> {
        if (command.kind === 'insert') {
            if (!await client.insertText(command.text)) {
                this.reportError();
            }
        } else if (command.kind === 'backspace') {
            await client.deleteForward(1);
        } else if (command.kind === 'enter') {
            if (this.enterType === inputMethodEngine.ENTER_KEY_TYPE_UNSPECIFIED ||
                this.enterType === inputMethodEngine.ENTER_KEY_TYPE_NEWLINE) {
                await client.insertText('\n');
            } else {
                await client.sendKeyFunction(this.enterType);
            }
        } else if (command.kind === 'hide' && controller !== undefined) {
            await controller.hide();
        } else if (command.kind === 'cursor_left') {
            await client.moveCursor(inputMethodEngine.Direction.CURSOR_LEFT);
        } else if (command.kind === 'cursor_right') {
            await client.moveCursor(inputMethodEngine.Direction.CURSOR_RIGHT);
        } else if (command.kind === 'cursor_up') {
            await client.moveCursor(inputMethodEngine.Direction.CURSOR_UP);
        } else if (command.kind === 'cursor_down') {
            await client.moveCursor(inputMethodEngine.Direction.CURSOR_DOWN);
        } else if (command.kind === 'select_all') {
            await client.sendExtendAction(inputMethodEngine.ExtendAction.SELECT_ALL);
        } else if (command.kind === 'copy') {
            await client.sendExtendAction(inputMethodEngine.ExtendAction.COPY);
        } else if (command.kind === 'cut') {
            await client.sendExtendAction(inputMethodEngine.ExtendAction.CUT);
        } else if (command.kind === 'paste') {
            await client.sendExtendAction(inputMethodEngine.ExtendAction.PASTE);
        }
    }

    private endSession(): void {
        this.session += 1;
        this.queue.reset();
        this.client = undefined;
        this.controller = undefined;
        this.enterType = inputMethodEngine.ENTER_KEY_TYPE_UNSPECIFIED;
        this.model.reset();
        this.sensitive = true;
        AppStorage.setOrCreate('sensitiveEditor', true);
        AppStorage.setOrCreate('keyboardSession', this.session);
        this.notify();
    }

    private notify(): void {
        AppStorage.setOrCreate('keyboardRevision', (AppStorage.get<number>('keyboardRevision') ?? 0) + 1);
    }

    private reportError(): void {
        AppStorage.setOrCreate('keyboardError', 'error_input');
    }
}

export const keyboardService: KeyboardService = new KeyboardService();
