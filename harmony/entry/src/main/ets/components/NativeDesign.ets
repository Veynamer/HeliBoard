import { deviceInfo } from '@kit.BasicServicesKit';
import { LengthMetrics } from '@kit.ArkUI';
import { HdsNavigationTitleBarOptions, ScrollEffectType } from '@kit.UIDesignKit';

export const USE_HDS_NAVIGATION: boolean = deviceInfo.sdkApiVersion >= 20 &&
    canIUse('SystemCapability.UIDesign.HDSComponent.Core');
export const USE_HDS_FLOATING_TABS: boolean = deviceInfo.sdkApiVersion >= 23 && USE_HDS_NAVIGATION;
export const PAGE_TITLE_INSET: number = USE_HDS_NAVIGATION ? 56 : 0;
export const TAB_CONTENT_INSET: number = 80;

export function nativeTitleBar(title: ResourceStr): HdsNavigationTitleBarOptions {
    return {
        content: { title: { mainTitle: title } },
        style: {
            scrollEffectOpts: {
                enableScrollEffect: true,
                scrollEffectType: ScrollEffectType.COMMON_BLUR,
                blurEffectiveStartOffset: LengthMetrics.vp(0),
                blurEffectiveEndOffset: LengthMetrics.vp(20)
            }
        }
    };
}
