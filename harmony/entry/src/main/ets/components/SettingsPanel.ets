import { common } from '@kit.AbilityKit';
import { i18n } from '@kit.LocalizationKit';
import { HdsNavigation, HdsNavDestination, HdsNavigationTitleMode, HdsNavDestinationTitleMode } from '@kit.UIDesignKit';
import { KeyboardOptions } from '../core/KeyboardOptions';
import { categoryTitle, changeSetting } from '../settings/SettingsCatalog';
import { settingsStore } from '../settings/SettingsStore';
import { USE_HDS_NAVIGATION, nativeTitleBar } from './NativeDesign';
import { SettingsHome } from './SettingsHome';
import { SettingsForm } from './SettingsForm';

@Component
export struct SettingsPanel {
    @Prop bottomInset: number = 0;
    @State options: KeyboardOptions = new KeyboardOptions();
    @State ready: boolean = false;
    @State busy: boolean = false;
    @State loadFailed: boolean = false;
    @State message: ResourceStr = '';
    @State interfaceLanguage: string = 'default';
    @State keyboardLanguage: string = 'ru';
    private paths: NavPathStack = new NavPathStack();
    private homeScroller: Scroller = new Scroller();
    private detailScroller: Scroller = new Scroller();
    private alive: boolean = false;

    aboutToAppear(): void {
        this.alive = true;
        this.load();
    }

    aboutToDisappear(): void {
        this.alive = false;
    }

    private async load(): Promise<void> {
        this.loadFailed = false;
        this.message = '';
        try {
            await settingsStore.reload(this.getUIContext().getHostContext() as common.UIAbilityContext);
            if (this.alive) {
                this.sync();
                this.ready = true;
            }
        } catch {
            if (this.alive) {
                this.ready = false;
                this.loadFailed = true;
                this.message = $r('app.string.error_load_settings');
            }
        }
    }

    private sync(): void {
        this.options = settingsStore.options.copy();
        this.keyboardLanguage = settingsStore.language;
        this.interfaceLanguage = settingsStore.interfaceLanguage;
    }

    private text(key: string): string {
        return this.getUIContext().getHostContext()!.resourceManager.getStringByNameSync(key);
    }

    private async save(options: KeyboardOptions): Promise<void> {
        if (!this.ready || this.busy) {
            return;
        }
        this.busy = true;
        this.message = '';
        try {
            await settingsStore.save(options);
        } catch {
            if (this.alive) { this.message = $r('app.string.error_save_settings'); }
        } finally {
            if (this.alive) {
                this.sync();
                this.busy = false;
            }
        }
    }

    private change(id: string, value: number): void {
        this.save(changeSetting(this.options, id, value));
    }

    private async selectKeyboardLanguage(language: string): Promise<void> {
        if (!this.ready || this.busy || language === this.keyboardLanguage) {
            return;
        }
        this.busy = true;
        this.message = '';
        try {
            await settingsStore.saveLanguage(language);
        } catch {
            if (this.alive) { this.message = $r('app.string.error_save_settings'); }
        } finally {
            if (this.alive) {
                this.sync();
                this.busy = false;
            }
        }
    }

    private async changeInterfaceLanguage(language: string): Promise<void> {
        if (!this.ready || this.busy || language === this.interfaceLanguage) {
            return;
        }
        this.busy = true;
        this.message = '';
        const previousLanguage = this.interfaceLanguage;
        try {
            i18n.System.setAppPreferredLanguage(language);
            try {
                await settingsStore.saveInterfaceLanguage(language);
            } catch {
                i18n.System.setAppPreferredLanguage(previousLanguage);
                if (this.alive) { this.message = $r('app.string.error_save_settings'); }
                return;
            }
            if (this.alive) { this.message = $r('app.string.restart_for_language'); }
        } catch {
            if (this.alive) { this.message = $r('app.string.error_language'); }
        } finally {
            if (this.alive) {
                this.sync();
                this.busy = false;
            }
        }
    }

    private confirmReset(): void {
        this.getUIContext().showAlertDialog({
            title: $r('app.string.reset_settings'), message: $r('app.string.reset_confirmation'),
            primaryButton: { value: $r('app.string.cancel'), action: () => {} },
            secondaryButton: { value: $r('app.string.reset'), action: () => this.save(new KeyboardOptions()) }
        });
    }

    @Builder
    home() {
        SettingsHome({ options: this.options, bottomInset: this.bottomInset, ready: this.ready, busy: this.busy,
            message: this.message, loadFailed: this.loadFailed, scroller: this.homeScroller,
            languageLabel: this.text(this.keyboardLanguage === 'ru' ? 'language_russian' : 'language_english'),
            onNavigate: (route: string) => {
                this.message = '';
                this.paths.pushPathByName(route, null);
            },
            onChange: (id: string, value: number) => this.change(id, value), onRetry: () => this.load() })
    }

    @Builder
    form(name: string) {
        SettingsForm({ route: name, options: this.options, bottomInset: this.bottomInset, scroller: this.detailScroller,
            interactive: this.ready && !this.busy, message: this.message, keyboardLanguage: this.keyboardLanguage,
            interfaceLanguage: this.interfaceLanguage, onChange: (id: string, value: number) => this.change(id, value),
            onKeyboardLanguage: (language: string) => this.selectKeyboardLanguage(language),
            onInterfaceLanguage: (language: string) => this.changeInterfaceLanguage(language),
            onReset: () => this.confirmReset() })
    }

    @Builder
    destination(name: string) {
        if (USE_HDS_NAVIGATION) {
            HdsNavDestination() {
                this.form(name)
            }.titleBar(nativeTitleBar(this.text(categoryTitle(name)))).titleMode(HdsNavDestinationTitleMode.MINI)
                .bindToScrollable([this.detailScroller])
                .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
        } else {
            NavDestination() {
                this.form(name)
            }.title(this.text(categoryTitle(name))).backgroundColor($r('sys.color.ohos_id_color_sub_background'))
        }
    }

    build() {
        Column() {
            if (USE_HDS_NAVIGATION) {
                HdsNavigation(this.paths) {
                    this.home()
                }.titleBar(nativeTitleBar($r('app.string.settings'))).titleMode(HdsNavigationTitleMode.MINI)
                    .mode(NavigationMode.Stack).hideBackButton(true).navDestination(this.destination)
                    .bindToScrollable([this.homeScroller]).width('100%').height('100%')
            } else {
                Navigation(this.paths) {
                    this.home()
                }.title($r('app.string.settings')).titleMode(NavigationTitleMode.Mini).mode(NavigationMode.Stack)
                    .hideBackButton(true).navDestination(this.destination).width('100%').height('100%')
            }
        }.width('100%').height('100%').backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
}
