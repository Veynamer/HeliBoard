@Component
export struct SettingsNotice {
    @Prop message: ResourceStr = '';
    @Prop retry: boolean = false;
    onRetry: () => void = () => {};

    build() {
        Column({ space: 12 }) {
            Text(this.message).fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary')).width('100%')
            if (this.retry) {
                Button($r('app.string.retry')).onClick(() => this.onRetry())
            }
        }.padding(16).width('100%')
    }
}
