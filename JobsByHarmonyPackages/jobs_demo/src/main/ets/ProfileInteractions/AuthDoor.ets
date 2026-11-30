import { Palette, paletteFor } from '../DemoCore';

export enum JobsAuthMode { Login, Register, Recovery }
export enum JobsAuthField { Account, Password, Confirmation }

export interface JobsAuthRequest {
  mode: JobsAuthMode;
  account: string;
  password: string;
  remember: boolean;
}

export interface JobsAuthFailure {
  field: JobsAuthField;
  message: string;
}

export interface JobsAuthSuggestion {
  account: string;
  password?: string;
}

@Component
export struct JobsAuthDoor {
  @Prop palette: Palette = paletteFor('system', false);
  @Prop suggestions: JobsAuthSuggestion[] = [];
  localize: (name: string) => string = (name: string) => name;
  onFeedback: () => void = () => {};
  submit: (request: JobsAuthRequest) => Promise<JobsAuthFailure | undefined> =
    async (_: JobsAuthRequest) => undefined;
  @State private mode: JobsAuthMode = JobsAuthMode.Login;
  @State private account: string = '';
  @State private password: string = '';
  @State private confirmation: string = '';
  @State private focus: number = -1;
  @State private showPassword: boolean = false;
  @State private showConfirmation: boolean = false;
  @State private remember: boolean = false;
  @State private busy: boolean = false;
  @State private failure: JobsAuthFailure | undefined = undefined;
  @State private selectedSuggestion: boolean = false;
  @State private shake: number = 0;
  private shakeTimer: number = -1;

  aboutToDisappear(): void {
    clearTimeout(this.shakeTimer);
  }

  private value(field: JobsAuthField): string {
    if (field === JobsAuthField.Account) return this.account;
    return field === JobsAuthField.Password ? this.password : this.confirmation;
  }

  private changed(field: JobsAuthField, value: string): void {
    this.failure = undefined;
    if (field === JobsAuthField.Account) {
      this.account = value;
      this.selectedSuggestion = false;
    } else if (field === JobsAuthField.Password) {
      this.password = value;
    } else {
      this.confirmation = value;
      if (this.error(field)) this.shakeField();
    }
  }

  private error(field: JobsAuthField): string {
    if (field === JobsAuthField.Confirmation && this.confirmation && this.confirmation !== this.password) {
      return this.localize('两次输入内容不一致');
    }
    return this.failure?.field === field ? this.failure.message : '';
  }

  private shouldSubmit(): boolean {
    const count = Array.from(this.password).length;
    return !this.busy && this.account.trim().length > 0 && count >= 4 && count <= 128 &&
      (this.mode === JobsAuthMode.Login || this.confirmation === this.password);
  }

  private title(): string {
    if (this.mode === JobsAuthMode.Login) return this.localize('登录');
    return this.localize(this.mode === JobsAuthMode.Register ? '注册' : '重置密码');
  }

  private changeMode(mode: JobsAuthMode): void {
    if (this.busy) return;
    this.mode = mode;
    this.password = '';
    this.confirmation = '';
    this.showPassword = false;
    this.showConfirmation = false;
    this.failure = undefined;
    this.getUIContext().getFocusController().clearFocus();
    this.onFeedback();
  }

  private shakeField(): void {
    clearTimeout(this.shakeTimer);
    this.shake = -5;
    this.getUIContext().animateTo({ duration: 110, curve: Curve.EaseInOut }, () => { this.shake = 4; });
    this.shakeTimer = setTimeout(() => {
      this.getUIContext().animateTo({ duration: 120, curve: Curve.EaseOut }, () => { this.shake = 0; });
    }, 110);
  }

  private async perform(): Promise<void> {
    if (!this.shouldSubmit()) return;
    this.busy = true;
    this.getUIContext().getFocusController().clearFocus();
    const request: JobsAuthRequest = {
      mode: this.mode, account: this.account.trim(), password: this.password, remember: this.remember
    };
    try {
      this.failure = await this.submit(request);
      if (this.failure) {
        this.shakeField();
      } else {
        this.password = '';
        this.confirmation = '';
        this.mode = JobsAuthMode.Login;
      }
    } catch {
      this.failure = { field: JobsAuthField.Password, message: this.localize('操作未完成') };
      this.shakeField();
    } finally {
      this.busy = false;
    }
  }

  private matchingSuggestions(): JobsAuthSuggestion[] {
    const query = this.account.trim().toLowerCase();
    return this.mode === JobsAuthMode.Login && this.focus === JobsAuthField.Account && !this.selectedSuggestion && query ?
      this.suggestions.filter((row: JobsAuthSuggestion) => row.account.toLowerCase().includes(query)).slice(0, 5) : [];
  }

  private matchOffset(account: string): number {
    return Math.max(0, account.toLowerCase().indexOf(this.account.trim().toLowerCase()));
  }

  @Builder
  private field(field: JobsAuthField, label: string, visible: boolean = false) {
    Column({ space: 3 }) {
      if (this.error(field)) {
        Text(this.error(field)).fontSize(13).fontColor(this.palette.danger).width('100%');
      }
      Row() {
        TextInput({ text: this.value(field), placeholder: this.localize(label) })
          .type(field === JobsAuthField.Account || visible ? InputType.Normal : InputType.Password)
          .showPasswordIcon(false).height(46).layoutWeight(1).fontColor(this.palette.text)
          .borderRadius(0).backgroundColor(Color.Transparent)
          .onFocus(() => { this.focus = field; })
          .onBlur(() => { if (this.focus === field) this.focus = -1; })
          .onChange((value: string) => this.changed(field, value));
        if (this.focus === field && this.value(field)) {
          Button('×').height(44).width(34).padding(0).accessibilityText(this.localize('清除输入'))
            .backgroundColor(Color.Transparent).fontColor(this.palette.accent)
            .onClick(() => this.changed(field, ''));
        }
        if (field !== JobsAuthField.Account) {
          Button(visible ? '◉' : '◎').height(44).width(34).padding(0)
            .accessibilityText(this.localize(visible ? '隐藏密码' : '显示密码'))
            .backgroundColor(Color.Transparent).fontColor(this.palette.accent)
            .onClick(() => {
              if (field === JobsAuthField.Password) this.showPassword = !this.showPassword;
              else this.showConfirmation = !this.showConfirmation;
            });
        }
      }.borderRadius(12).border({ width: 1, color: this.error(field) ? this.palette.danger : this.palette.border })
        .backgroundColor(this.palette.background).translate({ x: this.error(field) ? this.shake : 0 });
    }.width('100%');
  }

  @Builder
  private switchMode() {
    Column({ space: 8 }) {
      Text(this.mode === JobsAuthMode.Login ? '＋' : '←').fontSize(22).fontColor(this.palette.accent)
        .width(36).height(36).borderRadius(18).textAlign(TextAlign.Center).backgroundColor(this.palette.accentText);
      Text(this.localize(this.mode === JobsAuthMode.Login ? '新用户注册' : '返回登录'))
        .fontSize(14).fontColor(this.palette.accentText).textAlign(TextAlign.Center);
    }.justifyContent(FlexAlign.Center).width(58).padding(7).alignSelf(ItemAlign.Stretch)
      .backgroundColor(this.palette.accent)
      .onClick(() => this.changeMode(this.mode === JobsAuthMode.Login ? JobsAuthMode.Register : JobsAuthMode.Login));
  }

  build() {
    Row() {
      if (this.mode !== JobsAuthMode.Login) this.switchMode();
      Column({ space: 11 }) {
        Text(this.title()).fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.palette.text);
        this.field(JobsAuthField.Account, '用户名');
        ForEach(this.matchingSuggestions(), (item: JobsAuthSuggestion) => {
          Text() {
            Span(item.account.substring(0, this.matchOffset(item.account))).fontColor(this.palette.text);
            Span(item.account.substring(this.matchOffset(item.account), this.matchOffset(item.account) + this.account.trim().length))
              .fontColor(this.palette.accent).fontWeight(FontWeight.Bold);
            Span(item.account.substring(this.matchOffset(item.account) + this.account.trim().length)).fontColor(this.palette.text);
          }.width('100%').padding(7).onClick(() => {
            this.account = item.account;
            this.password = item.password ?? '';
            this.remember = item.password !== undefined;
            this.selectedSuggestion = true;
          });
        }, (item: JobsAuthSuggestion) => item.account);
        this.field(JobsAuthField.Password, '密码', this.showPassword);
        if (this.mode !== JobsAuthMode.Login) this.field(JobsAuthField.Confirmation, '确认密码', this.showConfirmation);
        if (this.mode === JobsAuthMode.Login) {
          Row({ space: 7 }) {
            Text((this.remember ? '☑ ' : '☐ ') + this.localize('记住密码'))
              .fontSize(13).fontColor(this.palette.accent).layoutWeight(1).onClick(() => { this.remember = !this.remember; });
            Text(this.localize('找回密码')).fontSize(13).fontColor(this.palette.accent)
              .onClick(() => this.changeMode(JobsAuthMode.Recovery));
          }.width('100%').height(43);
        }
        Button(this.title()).width('100%').height(46).enabled(this.shouldSubmit())
          .backgroundColor(this.palette.accent).fontColor(this.palette.accentText).onClick(() => { this.perform(); });
        Text('Jobs 荣誉出品').fontSize(12).fontColor(this.palette.muted).textAlign(TextAlign.Center);
      }.layoutWeight(1).padding(12);
      if (this.mode === JobsAuthMode.Login) this.switchMode();
    }.width('100%').borderRadius(18).clip(true).backgroundColor(this.palette.surface).alignItems(VerticalAlign.Center);
  }
}
