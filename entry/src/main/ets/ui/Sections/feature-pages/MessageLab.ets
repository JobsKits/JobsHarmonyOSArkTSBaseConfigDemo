import { Palette, paletteFor } from 'jobs_demo';
import { JobsAdvancedMessages, JobsMessageConfig, JobsMessageItem } from 'jobs_advanced_messages';

export function demoMessage(index: number): JobsMessageItem {
  return new JobsMessageItem('message-' + String(index))
    .byTitle('消息 ' + String(index))
    .bySubtitle('这是第 ' + String(index) + ' 条消息预览内容（演示用）')
    .byTime(String((8 + index) % 24).padStart(2, '0') + ':' + String(index * 3 % 60).padStart(2, '0'));
}

export function demoMessages(): JobsMessageItem[] {
  const items: JobsMessageItem[] = [];
  for (let index = 1; index <= 20; index++) {
    items.push(demoMessage(index));
  }
  return items;
}

@Component
export struct MessageLab {
  @Prop ordinary: boolean = false;
  palette: Palette = paletteFor('light', false);
  localize: (key: string) => string = (key: string): string => key;
  openOrdinary: () => void = () => {};
  openDetail: (item: JobsMessageItem) => void = (_item: JobsMessageItem) => {};
  @State private advanced: boolean = false;
  @State private active: JobsMessageItem | undefined = undefined;
  private advancedConfig: JobsMessageConfig = new JobsMessageConfig();

  private showAdvanced(): void {
    this.active = undefined;
    this.advancedConfig = new JobsMessageConfig().byItems(demoMessages().map((item: JobsMessageItem) =>
      item.byTap(() => { this.active = item; })));
    this.advanced = true;
  }

  @Builder
  private entry(title: string, action: () => void) {
    Row({ space: 12 }) {
      Text(this.localize(title)).fontSize(16).fontColor(this.palette.text).layoutWeight(1);
      Text('›').fontSize(22).fontColor(this.palette.muted);
    }.width('100%').height(54).padding({ left: 14, right: 14 }).borderRadius(12)
      .backgroundColor(this.palette.surface).onClick(action);
  }

  @Builder
  private sheet() {
    Stack({ alignContent: Alignment.Center }) {
      JobsAdvancedMessages({
        config: this.advancedConfig, theme: this.palette,
        title: this.localize('进阶系统消息页面'), localize: this.localize
      });
      if (this.active) {
        Row().width('100%').height('100%').backgroundColor(this.palette.overlay)
          .onClick(() => { this.active = undefined; });
        Column({ space: 12 }) {
          Text(this.active.title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.palette.text);
          Text(this.active.time).fontSize(13).fontColor(this.palette.muted);
          Text(this.active.subtitle).fontSize(16).fontColor(this.palette.text);
          Button(this.localize('关闭')).height(44).width('100%').onClick(() => { this.active = undefined; });
        }.width('85%').constraintSize({ maxWidth: 360 }).padding(18).borderRadius(16)
          .backgroundColor(this.palette.raised);
      }
    }.width('100%').height('100%');
  }

  build() {
    if (this.ordinary) {
      List({ space: 2 }) {
        ForEach(demoMessages(), (item: JobsMessageItem) => {
          ListItem() {
            Column({ space: 6 }) {
              Row({ space: 8 }) {
                Text(item.title).fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.palette.text).layoutWeight(1);
                Text(item.time).fontSize(13).fontColor(this.palette.muted);
              }.width('100%');
              Text(item.subtitle).fontSize(14).fontColor(this.palette.muted);
            }.width('100%').alignItems(HorizontalAlign.Start).padding(14)
              .borderRadius(10).backgroundColor(this.palette.surface).onClick(() => this.openDetail(item));
          }
        }, (item: JobsMessageItem) => item.id);
      }.width('100%').padding({ top: 6, left: 14, right: 14, bottom: 14 }).layoutWeight(1);
    } else {
      Column({ space: 8 }) {
        this.entry('一般站内信消息', this.openOrdinary);
        this.entry('进阶系统消息页面', () => this.showAdvanced());
      }.width('100%').padding({ top: 8, left: 14, right: 14 })
        .bindSheet($$this.advanced, this.sheet(), {
          height: SheetSize.LARGE, preferType: SheetType.BOTTOM, dragBar: true, showClose: true,
          backgroundColor: this.palette.background
        });
    }
  }
}
