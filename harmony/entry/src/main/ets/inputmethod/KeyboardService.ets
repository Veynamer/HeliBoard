import { inputMethodEngine, InputMethodExtensionContext } from '@kit.IMEKit';
import { display } from '@kit.ArkUI';
import { KeyboardModel, KeyboardCommand } from '../core/KeyboardModel';
import { SessionQueue } from '../core/SessionQueue';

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

    private onInputStart = (controller: inputMethodEngine.KeyboardController, client: inputMethodEngine.InputClient): void => {
        this.endSession();
        this.client = client;
        this.controller = controller;
        const session = this.session;
        AppStorage.setOrCreate('keyboardError', '');
        this.editorReady = this.readEditor(client, session);
        this.panelReady.then(async () => {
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
        const engine = inputMethodEngine.getInputMethodAbility();
        this.engine = engine;
        const lifecycle = ++this.lifecycle;
        engine.on('inputStart', this.onInputStart);
        engine.on('inputStop', this.onInputStop);
        display.on('change', this.onDisplayChange);
        this.panelReady = this.createPanel(engine, context, lifecycle);
        this.panelReady.catch(() => this.reportError());
    }

    async stop(): Promise<void> {
        this.lifecycle += 1;
        this.endSession();
        this.engine?.off('inputStart', this.onInputStart);
        this.engine?.off('inputStop', this.onInputStop);
        display.off('change', this.onDisplayChange);
        const panel = this.panel;
        this.panel = undefined;
        if (panel !== undefined && this.engine !== undefined) {
            await this.engine.destroyPanel(panel);
        }
        this.engine = undefined;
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
        const density = screen.densityPixels;
        const landscape = screen.width > screen.height;
        const height = Math.round(Math.min((landscape ? 236 : 310) * density, screen.height * 0.55));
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
            this.enterType = editor.enterKeyType;
            switch (editor.enterKeyType) {
                case inputMethodEngine.ENTER_KEY_TYPE_SEARCH: this.model.enterLabel = 'Поиск'; break;
                case inputMethodEngine.ENTER_KEY_TYPE_SEND: this.model.enterLabel = 'Отпр.'; break;
                case inputMethodEngine.ENTER_KEY_TYPE_DONE: this.model.enterLabel = 'Готово'; break;
                case inputMethodEngine.ENTER_KEY_TYPE_NEXT: this.model.enterLabel = 'Далее'; break;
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
        const command = this.model.press(value);
        this.notify();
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
        }
    }

    private endSession(): void {
        this.session += 1;
        this.queue.reset();
        this.client = undefined;
        this.controller = undefined;
        this.enterType = inputMethodEngine.ENTER_KEY_TYPE_UNSPECIFIED;
        this.model.reset();
        this.notify();
    }

    private notify(): void {
        AppStorage.setOrCreate('keyboardRevision', (AppStorage.get<number>('keyboardRevision') ?? 0) + 1);
    }

    private reportError(): void {
        AppStorage.setOrCreate('keyboardError', 'Ошибка ввода. Коснитесь поля ещё раз.');
    }
}

export const keyboardService: KeyboardService = new KeyboardService();
