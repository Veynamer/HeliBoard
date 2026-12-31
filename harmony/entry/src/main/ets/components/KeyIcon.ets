export function iconResource(name: string): Resource {
    switch (name) {
        case 'shift': return $r('app.media.ic_shift');
        case 'shift_on': return $r('app.media.ic_shift_filled');
        case 'more': return $r('app.media.ic_more');
        case 'info': return $r('app.media.ic_info');
        case 'caps': return $r('app.media.ic_caps');
        case 'backspace': return $r('app.media.ic_backspace');
        case 'enter': return $r('app.media.ic_enter');
        case 'globe': return $r('app.media.ic_globe');
        case 'smile': return $r('app.media.ic_smile');
        case 'edit': return $r('app.media.ic_edit');
        case 'settings': return $r('app.media.ic_settings');
        case 'appearance': return $r('app.media.ic_edit');
        case 'down': return $r('app.media.ic_down');
        case 'left': return $r('app.media.ic_left');
        case 'right': return $r('app.media.ic_right');
        case 'up': return $r('app.media.ic_up');
        case 'copy': return $r('app.media.ic_copy');
        case 'cut': return $r('app.media.ic_cut');
        case 'select': return $r('app.media.ic_select');
        case 'keyboard': return $r('app.media.ic_keyboard');
        default: return $r('app.media.ic_keyboard');
    }
}

@Component
export struct KeyIcon {
    @Prop name: string = 'keyboard';
    @Prop tint: ResourceColor = $r('app.color.text_primary');
    iconSize: number = 23;

    build() {
        Image(iconResource(this.name)).width(this.iconSize).height(this.iconSize).fillColor(this.tint).draggable(false)
    }
}
