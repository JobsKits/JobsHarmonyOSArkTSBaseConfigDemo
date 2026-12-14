import { common } from '@kit.AbilityKit';
import { vibrator } from '@kit.SensorServiceKit';
import { media } from '@kit.MediaKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { JobsMediaSource, JobsMediaSourceSheet } from 'jobs_media_source_sheet';
import {
  JobsAuthDoor, JobsAuthFailure, JobsAuthField, JobsAuthMode, JobsAuthRequest, JobsAuthSuggestion,
  JobsAvatarHistory, JobsAvatarMedia, Palette, paletteFor
} from 'jobs_demo';

@Component
export struct ProfileInteractionsLab {
  @Prop demoId: string = '';
  @Prop palette: Palette = paletteFor('system', false);
  @StorageProp('jobsDemo.foreground') foreground: boolean = true;
  localize: (text: string) => string = (text: string) => text;
  @State private items: JobsAvatarMedia[] = [];
  @State private suggestions: JobsAuthSuggestion[] = [];
  @State private currentAccount: string = '';
  @State private picking: boolean = false;
  @State private openingSystemPicker: boolean = false;
  @State private removing: string = '';
  @State private status: string = '';
  private readonly accounts: Map<string, string> = new Map();
  private player: media.AVPlayer | undefined;
  private visible: boolean = false;
  private nextSource: JobsMediaSource = JobsMediaSource.Cancel;

  aboutToAppear(): void {
    this.visible = true;
    this.items = this.examples();
  }

  aboutToDisappear(): void {
    this.visible = false;
    this.player?.release().catch(() => {});
    this.player = undefined;
  }

  private examples(): JobsAvatarMedia[] {
    return [
      { id: 'logo', preview: $rawfile('jobs_logo.png') },
      { id: 'film', preview: $rawfile('profile-video-preview.gif'), video: $rawfile('profile-sample.mp4') },
      { id: 'landscape', preview: $rawfile('jobs_splash.jpg') }
    ];
  }

  private select(id: string): void {
    const item = this.items.find((sample: JobsAvatarMedia) => sample.id === id);
    if (item) this.items = [item, ...this.items.filter((row: JobsAvatarMedia) => row.id !== id)];
  }

  private async openMediaSource(source: JobsMediaSource): Promise<void> {
    this.openingSystemPicker = true;
    this.status = '';
    try {
      let uri: string = '';
      if (source === JobsMediaSource.Library) {
        const picker = new photoAccessHelper.PhotoViewPicker();
        const result = await picker.select({
          MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
          maxSelectNumber: 1
        });
        uri = result.photoUris[0] ?? '';
      } else if (source === JobsMediaSource.Camera) {
        const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
        const result = await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO], {
          cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
        });
        if (result.resultCode === 0) uri = result.resultUri;
      }
      if (this.visible && uri.length > 0) {
        this.items = [{ id: `import-${Date.now()}`, preview: uri }, ...this.items];
      }
    } catch {
      if (this.visible) this.status = this.localize('读取媒体失败');
    } finally {
      if (this.visible) this.openingSystemPicker = false;
    }
  }

  @Builder
  private mediaSourceSheet() {
    JobsMediaSourceSheet({
      libraryTitle: this.localize('相册'),
      cameraTitle: this.localize('照相'),
      cancelTitle: this.localize('取消'),
      cardColor: this.palette.surface,
      labelColor: this.palette.text,
      choose: (source: JobsMediaSource) => {
        this.nextSource = source;
        this.picking = false;
      }
    });
  }

  private feedback(): void {
    vibrator.startVibration({ type: 'time', duration: 20 }, { id: 0, usage: 'touch' }).catch(() => {});
    this.playSound().catch(() => {});
  }

  private async playSound(): Promise<void> {
    if (this.player) return;
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    const player = await media.createAVPlayer();
    if (!this.visible || this.player) {
      await player.release();
      return;
    }
    this.player = player;
    const name = 'profile-whoosh.wav';
    try {
      const fd = await context.resourceManager.getRawFd(name);
      if (!this.visible || this.player !== player) {
        await context.resourceManager.closeRawFd(name);
        return;
      }
      player.on('stateChange', (state: media.AVPlayerState) => {
        if (state === 'initialized') player.prepare().catch(() => this.releaseFeedback(player));
        if (state === 'prepared') player.play().catch(() => this.releaseFeedback(player));
        if (state === 'completed' || state === 'error') this.releaseFeedback(player);
        if (state === 'released') context.resourceManager.closeRawFd(name).catch(() => {});
      });
      player.fdSrc = fd;
    } catch {
      this.releaseFeedback(player);
    }
  }

  private releaseFeedback(player: media.AVPlayer): void {
    if (this.player !== player) return;
    this.player = undefined;
    player.release().catch(() => {});
  }

  private async submit(request: JobsAuthRequest): Promise<JobsAuthFailure | undefined> {
    const password = this.accounts.get(request.account);
    if (request.mode === JobsAuthMode.Register) {
      if (password !== undefined) return { field: JobsAuthField.Account, message: this.localize('用户名已经被注册') };
      this.accounts.set(request.account, request.password);
      this.status = this.localize('注册成功');
      return undefined;
    }
    if (password === undefined) return { field: JobsAuthField.Account, message: this.localize('不存在此用户名') };
    if (request.mode === JobsAuthMode.Recovery) {
      this.accounts.set(request.account, request.password);
      this.suggestions = this.suggestions.map((item: JobsAuthSuggestion): JobsAuthSuggestion =>
        item.account === request.account ? { account: item.account } : item);
      this.status = this.localize('密码已重置');
      return undefined;
    }
    if (password !== request.password) return { field: JobsAuthField.Password, message: this.localize('密码错误') };
    const suggestion: JobsAuthSuggestion = { account: request.account };
    if (request.remember) suggestion.password = request.password;
    this.suggestions = [suggestion, ...this.suggestions.filter((item: JobsAuthSuggestion) => item.account !== request.account)];
    this.currentAccount = request.account;
    this.status = '';
    return undefined;
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        if (this.demoId === 'JobsAvatarHistoryDemoVC') {
          JobsAvatarHistory({
            items: this.items, palette: this.palette,
            foreground: this.foreground && !this.picking && !this.openingSystemPicker && !this.removing,
            onChoose: () => { this.picking = true; },
            onSelect: (id: string) => this.select(id),
            onRemove: (id: string) => { if (this.items[0]?.id !== id) this.removing = id; },
            onExpand: () => this.feedback()
          }).bindSheet(this.picking, this.mediaSourceSheet(), {
            height: 210,
            preferType: SheetType.BOTTOM,
            dragBar: false,
            showClose: false,
            onDisappear: () => {
              this.picking = false;
              const source = this.nextSource;
              this.nextSource = JobsMediaSource.Cancel;
              if (source !== JobsMediaSource.Cancel) {
                this.openMediaSource(source);
              }
            }
          });
          if (this.status) Text(this.status).fontSize(14).fontColor(this.palette.muted);
          if (this.removing) {
            Row({ space: 10 }) {
              Button(this.localize('取消')).onClick(() => { this.removing = ''; });
              Button(this.localize('删除')).backgroundColor(this.palette.danger).onClick(() => {
                this.items = this.items.filter((item: JobsAvatarMedia) => item.id !== this.removing);
                this.removing = '';
              });
            }
          }
        } else if (this.currentAccount) {
          Text(this.currentAccount).fontColor(this.palette.text).fontSize(20);
          Button(this.localize('退出登录')).onClick(() => { this.currentAccount = ''; });
        } else {
          JobsAuthDoor({
            palette: this.palette, suggestions: this.suggestions, localize: this.localize,
            onFeedback: () => this.feedback(), submit: (request: JobsAuthRequest) => this.submit(request)
          });
          if (this.status) Text(this.status).fontSize(14).fontColor(this.palette.muted);
        }
      }.width('100%').padding(14);
    }.layoutWeight(1).width('100%');
  }
}
