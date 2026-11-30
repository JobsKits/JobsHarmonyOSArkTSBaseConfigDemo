import { Palette, paletteFor } from '../DemoCore';

export interface JobsAvatarMedia {
  id: string;
  preview: ResourceStr;
  video?: Resource;
}

@Component
export struct JobsAvatarHistory {
  @Prop @Watch('mediaChanged') items: JobsAvatarMedia[] = [];
  @Prop palette: Palette = paletteFor('system', false);
  @Prop allowsAutomaticPaging: boolean = true;
  @Prop @Watch('foregroundChanged') foreground: boolean = true;
  onChoose: () => void = () => {};
  onSelect: (id: string) => void = (_: string) => {};
  onRemove: (id: string) => void = (_: string) => {};
  onExpand: () => void = () => {};
  @State private headerHeight: number = 96;
  @State private expanded: boolean = false;
  @State private dragging: boolean = false;
  @State private page: number = 0;
  @State private muted: boolean = true;
  @State private videoReady: boolean = false;
  @State private videoFailed: boolean = false;
  private readonly pullDistance: number = 83;
  private readonly closedHeight: number = 96;
  private readonly openHeight: number = 272;

  private mediaChanged(): void {
    if (this.items.length === 0) {
      this.headerHeight = this.closedHeight;
      this.expanded = false;
    }
    this.page = Math.min(this.page, Math.max(0, this.items.length - 1));
    this.muted = true;
    this.resetVideoState();
  }

  private foregroundChanged(): void {
    this.muted = true;
    this.resetVideoState();
  }

  private resetVideoState(): void {
    this.videoReady = false;
    this.videoFailed = false;
  }

  private canTurnAutomatically(): boolean {
    return this.allowsAutomaticPaging && this.foreground && !this.dragging && this.items.length > 1 &&
      !this.items.some((item: JobsAvatarMedia) => item.video !== undefined);
  }

  private finish(offset: number, cancelled: boolean): void {
    const open = !cancelled && !this.expanded && offset >= this.pullDistance && this.items.length > 0;
    const close = !cancelled && this.expanded && offset < -this.pullDistance / 2;
    const selected = close ? this.items[this.page]?.id : undefined;
    this.dragging = false;
    this.getUIContext().animateTo({ duration: 210, curve: Curve.EaseOut }, () => {
      if (open || close) {
        this.expanded = open;
        this.page = 0;
        this.muted = true;
        this.resetVideoState();
      }
      this.headerHeight = this.expanded ? this.openHeight : this.closedHeight;
    });
    if (open) this.onExpand();
    if (selected !== undefined) this.onSelect(selected);
  }

  @Builder
  private slide(item: JobsAvatarMedia, index: number) {
    Stack({ alignContent: Alignment.TopEnd }) {
      if (item.video && this.foreground && !this.dragging && this.page === index && !this.videoFailed) {
        Stack({ alignContent: Alignment.Center }) {
          Video({ src: item.video, previewUri: item.preview }).width('100%').height('100%')
            .objectFit(ImageFit.Cover).autoPlay(true).loop(true).controls(false).muted(this.muted)
            .onStart(() => { if (this.page === index) this.videoReady = true; })
            .onUpdate(() => { if (this.page === index) this.videoReady = true; })
            .onError(() => { if (this.page === index) this.videoFailed = true; });
          if (!this.videoReady) {
            LoadingProgress().width(48).height(48).padding(8).borderRadius(12)
              .backgroundColor('#B3000000').color(Color.White)
              .accessibilityText('视频加载中');
          }
        }.width('100%').height('100%').onClick(this.onChoose);
        Button(this.muted ? '🔇' : '🔊', { type: ButtonType.Circle })
          .width(44).height(44).margin(10)
          .backgroundColor('#B3000000').accessibilityText(this.muted ? '开启声音' : '关闭声音')
          .onClick(() => { this.muted = !this.muted; });
      } else {
        Image(item.preview).width('100%').height('100%').objectFit(ImageFit.Cover)
          .syncLoad(false).alt('头像').onClick(this.onChoose);
      }
    }.width('100%').height('100%').clip(true)
      .gesture(LongPressGesture().onAction(() => this.onRemove(item.id)));
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (this.expanded) {
        Swiper() {
          ForEach(this.items, (item: JobsAvatarMedia, index: number) => { this.slide(item, index); },
            (item: JobsAvatarMedia) => item.id);
        }.width('100%').height('100%').index(this.page).autoPlay(this.canTurnAutomatically())
          .indicator(this.items.length > 1).interval(5000).loop(this.items.length > 1)
          .onChange((index: number) => {
            if (this.page !== index) {
              this.muted = true;
              this.resetVideoState();
            }
            this.page = index;
          });
      } else if (this.items.length > 0) {
        Image(this.items[0].preview).width(84).height(84).objectFit(ImageFit.Cover)
          .borderRadius(16).clip(true).alt('编辑头像').onClick(this.onChoose);
      } else {
        Button('编辑头像').onClick(this.onChoose);
      }
    }.width('100%').height(this.headerHeight).backgroundColor(this.palette.surface).clip(true)
      .parallelGesture(PanGesture({ direction: PanDirection.Vertical, distance: 8 })
        .onActionStart(() => {
          this.dragging = true;
          this.resetVideoState();
        })
        .onActionUpdate((event: GestureEvent) => {
          const base = this.expanded ? this.openHeight : this.closedHeight;
          const extent = this.openHeight - this.closedHeight;
          this.headerHeight = Math.max(this.closedHeight, Math.min(this.openHeight, base + extent * event.offsetY / this.pullDistance));
        })
        .onActionEnd((event: GestureEvent) => this.finish(event.offsetY, false))
        .onActionCancel(() => this.finish(0, true)));
  }
}
