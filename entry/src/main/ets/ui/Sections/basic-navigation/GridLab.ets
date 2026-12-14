import { common } from '@kit.AbilityKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { Palette } from 'jobs_demo';
import { JobsGridLabels, JobsGridMedia, JobsMediaGrid, JobsMediaPreview } from 'jobs_media_grid';
import { JobsMediaSource, JobsMediaSourceSheet } from 'jobs_media_source_sheet';

@Component
export struct GridLab {
  @Prop palette: Palette;
  @Prop moments: boolean = false;
  @State editing: boolean = true;
  @State dragging: boolean = false;
  @State showingSources: boolean = false;
  @State previewIndex: number = -1;
  @State menuOpen: boolean = false;
  @State liked: boolean = false;
  @State commentOpen: boolean = false;
  @State comment: string = '';
  @State postedComment: string = '';
  @State expanded: boolean = false;
  @State status: string = '';
  @State items: JobsGridMedia[] = [
    { id: 'splashPhoto', name: '开屏图片', source: $rawfile('jobs_splash.jpg'), video: false },
    { id: 'splashVideo', name: '开屏视频', source: $rawfile('welcome_video.mp4'), poster: $rawfile('jobs_splash.jpg'), video: true },
    { id: 'gif', name: '动图', source: $rawfile('profile-video-preview.gif'), video: false }
  ];
  private labels: JobsGridLabels = { add: '添加资源', trash: '拖动到此处进行删除', close: '关闭预览', mute: '关闭声音', unmute: '开启声音' };
  private sequence: number = 0;

  private async pick(source: JobsMediaSource): Promise<void> {
    this.showingSources = false;
    if (source === JobsMediaSource.Cancel || this.items.length >= 9) { return; }
    try {
      if (source === JobsMediaSource.Camera) {
        const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
        const result = await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO, cameraPicker.PickerMediaType.VIDEO],
          { cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK });
        if (result.resultCode === 0 && result.resultUri) {
          this.add([result.resultUri], result.mediaType === cameraPicker.PickerMediaType.VIDEO);
        }
      } else {
        const option = new photoAccessHelper.PhotoSelectOptions();
        option.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_VIDEO_TYPE;
        option.maxSelectNumber = 9 - this.items.length;
        const result = await new photoAccessHelper.PhotoViewPicker().select(option);
        this.add(result.photoUris);
      }
    } catch (_) {
      this.status = '暂无法添加资源';
    }
  }

  private add(uris: string[], cameraVideo: boolean = false): void {
    const additions: JobsGridMedia[] = [];
    for (const uri of uris) {
      if (!uri || this.items.length + additions.length >= 9) { continue; }
      const video = cameraVideo || /(?:\/video\/|\bVID_|\.(?:mp4|mov)(?:$|[?#]))/i.test(uri);
      this.sequence += 1;
      additions.push({ id: 'selection-' + this.sequence, source: uri, name: video ? '视频' : '图片', video: video });
    }
    this.items = this.items.concat(additions);
  }

  @Builder private sources() {
    JobsMediaSourceSheet({ libraryTitle: '相册', cameraTitle: '相机', cancelTitle: '取消',
      cardColor: this.palette.raised, labelColor: this.palette.text, separatorColor: this.palette.border,
      choose: (source: JobsMediaSource) => { this.pick(source); } });
  }

  @Builder private preview() {
    JobsMediaPreview({ items: this.items, labels: this.labels, initialIndex: this.previewIndex,
      onClose: () => { this.previewIndex = -1; } });
  }

  @Builder private momentHeader() {
    Row({ space: 10 }) {
      Text('林').fontColor(Color.White).fontSize(19).fontWeight(FontWeight.Bold)
        .backgroundColor(this.palette.accent).width(36).height(36).borderRadius(7).textAlign(TextAlign.Center);
      Text('林遥').fontColor(this.palette.text).fontSize(16).fontWeight(FontWeight.Bold);
    }.width('100%');
    Column({ space: 4 }) {
      Text('沿着岸边走到日落，停下来拍了几张照片。风吹过长街，路灯一点一点亮起来。' +
        (this.expanded ? '我们想起很久以前也在这里走过，于是把那天的故事重新说了一遍。' : '…'))
        .fontColor(this.palette.text).fontSize(15);
      Text(this.expanded ? '收起' : '显示').fontColor(this.palette.accent)
        .onClick(() => { this.expanded = !this.expanded; this.menuOpen = false; });
    }.width('100%').alignItems(HorizontalAlign.Start).onClick(() => this.menuOpen = false);
  }

  @Builder private momentFooter() {
    Row() {
      Text('10:09').fontColor(this.palette.muted);
      Blank();
      if (this.menuOpen) {
        Row({ space: 14 }) {
          Button(this.liked ? '♥ 取消 1' : '♡ 点赞').fontSize(13).height(36)
            .backgroundColor(Color.Transparent).fontColor(this.palette.text)
            .onClick(() => { this.liked = !this.liked; this.menuOpen = false; });
          Divider().vertical(true).height(16).color(this.palette.border);
          Button('▢ 评论').fontSize(13).height(36).backgroundColor(Color.Transparent).fontColor(this.palette.text)
            .onClick(() => { this.commentOpen = true; this.menuOpen = false; });
        }.height(36).width(208).justifyContent(FlexAlign.Center).backgroundColor(this.palette.surface).borderRadius(8);
      }
      Button('⋯').fontSize(20).height(44).backgroundColor(Color.Transparent).fontColor(this.palette.text)
        .onClick(() => this.menuOpen = !this.menuOpen);
    }.width('100%');
    if (this.commentOpen) {
      Row({ space: 8 }) {
        TextInput({ text: this.comment, placeholder: '写评论' }).layoutWeight(1).defaultFocus(true)
          .backgroundColor(this.palette.surface).fontColor(this.palette.text).onChange((value: string) => this.comment = value);
        Button('发送').enabled(this.comment.trim().length > 0)
          .onClick(() => { this.postedComment = this.comment.trim(); this.comment = ''; this.commentOpen = false; });
      }.width('100%');
    }
    if (this.postedComment) { Text(this.postedComment).width('100%').fontColor(this.palette.text); }
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        if (this.moments) {
          this.momentHeader();
        } else {
          Row() {
            Text('编辑模式').layoutWeight(1).fontColor(this.palette.text);
            Toggle({ type: ToggleType.Switch, isOn: this.editing }).onChange((value: boolean) => this.editing = value);
          }.width('100%');
        }
        JobsMediaGrid({ items: this.items, editing: !this.moments && this.editing, labels: this.labels,
          foreground: this.palette.text, surface: this.palette.surface,
          onAdd: () => this.showingSources = true,
          onPreview: (index: number) => { this.menuOpen = false; this.previewIndex = index; },
          onChange: (items: JobsGridMedia[]) => this.items = items,
          onDragChange: (dragging: boolean) => this.dragging = dragging });
        if (this.moments) { this.momentFooter(); }
        if (this.status) Text(this.status).fontColor(this.palette.muted);
      }.width('100%').padding(16);
    }.width('100%').layoutWeight(1).enableScrollInteraction(!this.dragging).onScrollStart(() => this.menuOpen = false)
      .bindSheet(this.showingSources, this.sources(), { height: SheetSize.FIT_CONTENT, onDisappear: () => this.showingSources = false })
      .bindContentCover(this.previewIndex >= 0, this.preview(), { onDisappear: () => this.previewIndex = -1 });
  }
}
