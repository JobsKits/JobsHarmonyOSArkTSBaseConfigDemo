import { common } from '@kit.AbilityKit';
import { Palette } from 'jobs_demo';
import { Demo, DemoResponse, DemoMessage } from 'jobs_mobile_db';

@Component
export struct MobileDatabaseLab {
  @Prop palette: Palette;
  localize: (label: string) => string = (label: string) => label;

  @State private account: string = 'A';
  @State private version: string = 'JobsMobileDB';
  @State private result: string = '';
  @State private count: number = 0;
  @State private page: number = 0;
  @State private pending: number = 0;
  @State private sent: number = 0;
  @State private rows: DemoMessage[] = [];
  @State private busy: boolean = false;
  private active: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    this.run('status', '离线消息与回执');
  }

  aboutToDisappear(): void {
    this.active = false;
  }

  private async run(action: string, title: string, target: string = this.account, page: number = 0): Promise<void> {
    if (!this.active || this.busy) return;
    this.busy = true;
    this.result = this.localize(title) + '…';
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const data: DemoResponse = await Demo.execute(context.filesDir, target, action, page);
      if (!this.active) return;
      if (!data.ok || !data.verified) {
        this.result = this.localize('校验失败') + ' · ' + (data.error ?? 'response');
        return;
      }
      this.result = '✓ ' + this.localize(title) + ' · ' + data.elapsedMs.toFixed(2) + ' ms';
      // 测速结果只更新耗时栏，保留当前账号与分页。
      if (action === 'bench') return;
      this.version = 'JobsMobileDB ' + data.version + ' · SQLite ' + data.engine;
      this.account = target;
      this.page = data.page;
      this.count = data.count;
      this.pending = data.pending;
      this.sent = data.sent;
      this.rows = data.rows;
    } catch {
      if (this.active) this.result = this.localize('校验失败') + ' · N-API';
    } finally {
      if (this.active) this.busy = false;
    }
  }

  private select(action: string, title: string): void {
    if (action === 'switch') {
      this.run('status', title, this.account === 'A' ? 'B' : 'A');
    } else if (action === 'previous' || action === 'next') {
      this.run('page', title, this.account, this.page + (action === 'next' ? 1 : -1));
    } else if (action === 'reset') {
      this.getUIContext().showAlertDialog({
        title: this.localize(title) + ' · ' + this.account + '？',
        message: 'JobsMobileDB',
        primaryButton: { value: this.localize('取消'), action: () => {} },
        secondaryButton: { value: this.localize('确定'), action: () => { this.run(action, title); } }
      });
    } else {
      this.run(action, title);
    }
  }

  @Builder
  private control(title: string, action: string, enabled: boolean = true) {
    Button(this.localize(title), { type: ButtonType.Normal })
      .id('jobs.mobiledb.' + action).layoutWeight(1).constraintSize({ minHeight: 48 })
      .padding({ left: 6, right: 6 }).borderRadius(10).fontSize(15)
      .backgroundColor(action === 'seed' || action === 'send' ? this.palette.accent : this.palette.surface)
      .fontColor(action === 'seed' || action === 'send' ? this.palette.accentText :
        action === 'reset' ? this.palette.danger : this.palette.accent)
      .enabled(!this.busy && enabled)
      .onClick(() => this.select(action, title));
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Column({ space: 6 }) {
          Text(this.version).fontSize(14).fontColor(this.palette.muted);
          Text(this.localize('账号') + ' ' + this.account + '   ·   ' + this.localize('消息') + ' ' + this.count +
            '   ·   ' + (this.page + 1) + '/' + Math.max(1, Math.ceil(this.count / 50)))
            .fontSize(17).fontWeight(FontWeight.Medium).fontColor(this.palette.text);
          Text(this.localize('待发送') + ' ' + this.pending + '   ·   ' + this.localize('已发送') + ' ' + this.sent)
            .fontSize(16).fontColor(this.palette.text);
          Text(this.result).fontSize(14).fontColor(this.palette.muted);
        }.alignItems(HorizontalAlign.Start).width('100%').padding(14)
        .backgroundColor(this.palette.surface).borderRadius(12);
        Row({ space: 8 }) {
          this.control('写入 1,000 条', 'seed');
          this.control('离线发送', 'send', this.count >= 1000);
        }.width('100%');
        Row({ space: 8 }) {
          this.control('重开校验', 'reopen');
          this.control('重复确认', 'ack', this.count === 1001);
        }.width('100%');
        Row({ space: 8 }) {
          this.control('回滚校验', 'rollback');
          this.control('切换账号', 'switch');
        }.width('100%');
        Row({ space: 8 }) {
          this.control('万条测速', 'bench');
          this.control('清空本账号', 'reset');
        }.width('100%');
        Row({ space: 8 }) {
          this.control('上一页', 'previous', this.page > 0);
          this.control('下一页', 'next', (this.page + 1) * 50 < this.count);
        }.width('100%');
        if (!this.busy && this.count === 0) {
          Text(this.localize('请先写入消息')).fontColor(this.palette.muted).fontSize(15);
        }
        ForEach(this.rows, (row: DemoMessage) => {
          Row() {
            Text(row.body).fontSize(16).fontColor(this.palette.text).layoutWeight(1);
            if (row.state !== 'history') {
              Text(this.localize(row.state === 'sent' ? '已发送' : '待发送')).fontColor(this.palette.accent);
            }
          }.width('100%').padding(8);
        }, (row: DemoMessage) => row.id + '-' + row.state);
      }.width('100%').padding(16);
    }.width('100%').layoutWeight(1);
  }
}
