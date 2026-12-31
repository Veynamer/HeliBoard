import { SettingsPanel } from '../components/SettingsPanel';

@Entry
@Component
struct Settings {
    build() {
        Column() {
            SettingsPanel()
        }.width('100%').height('100%')
    }
}
