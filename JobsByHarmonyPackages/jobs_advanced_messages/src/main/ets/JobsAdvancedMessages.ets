export interface JobsMessageTheme {
  background: string;
  surface: string;
  raised: string;
  text: string;
  muted: string;
  accent: string;
  danger: string;
  overlay: string;
}

export class JobsMessageAction {
  readonly title: string;
  readonly color: string;
  readonly run: () => void;

  constructor(title: string, color: string, run: () => void) {
    this.title = title;
    this.color = color;
    this.run = run;
  }
}

export class JobsMessageItem {
  title: string = '';
  subtitle: string = '';
  time: string = '';
  pinned: boolean = false;
  tap: () => void = () => {};
  swipeActions?: (item: JobsMessageItem) => JobsMessageAction[];

  readonly id: string;

  constructor(id: string) {
    this.id = id;
  }

  byTitle(value: string): JobsMessageItem {
    this.title = value;
    return this;
  }

  bySubtitle(value: string): JobsMessageItem {
    this.subtitle = value;
    return this;
  }

  byTime(value: string): JobsMessageItem {
    this.time = value;
    return this;
  }

  byPinned(value: boolean): JobsMessageItem {
    this.pinned = value;
    return this;
  }

  byTap(value: () => void): JobsMessageItem {
    this.tap = value;
    return this;
  }

  bySwipeActions(value: (item: JobsMessageItem) => JobsMessageAction[]): JobsMessageItem {
    this.swipeActions = value;
    return this;
  }
}

export class JobsMessageConfig {
  items: JobsMessageItem[] = [];
  allowsContextMenu: boolean = true;
  opensGrid: boolean = false;
  onDelete?: (items: JobsMessageItem[]) => string[];

  byItems(value: JobsMessageItem[]): JobsMessageConfig {
    const ids = new Set<string>();
    this.items = value.filter((item: JobsMessageItem) => {
      if (!item.id || ids.has(item.id)) return false;
      ids.add(item.id);
      return true;
    });
    return this;
  }

  byAllowsContextMenu(value: boolean): JobsMessageConfig {
    this.allowsContextMenu = value;
    return this;
  }

  byGrid(value: boolean): JobsMessageConfig {
    this.opensGrid = value;
    return this;
  }

  byOnDelete(value: (items: JobsMessageItem[]) => string[]): JobsMessageConfig {
    this.onDelete = value;
    return this;
  }
}

@Builder function emptyRow(_item: JobsMessageItem) {}
@Builder function emptySelection(_item: JobsMessageItem, _checked: boolean) {}

@Component
export struct JobsAdvancedMessages {
  config: JobsMessageConfig = new JobsMessageConfig();
  theme: JobsMessageTheme = {
    background: '#FFFFFF', surface: '#F2F2F7', raised: '#FFFFFF', text: '#151518', muted: '#5D6068',
    accent: '#0069D9', danger: '#B82432', overlay: '#70000000'
  };
  title: string = '进阶系统消息页面';
  localize: (value: string) => string = (value: string): string => value;
  @BuilderParam rowContent: (item: JobsMessageItem) => void = emptyRow;
  @BuilderParam selectionContent: (item: JobsMessageItem, checked: boolean) => void = emptySelection;
  usesCustomRow: boolean = false;
  usesCustomSelection: boolean = false;

  @State private items: JobsMessageItem[] = [];
  @State private pinned: string[] = [];
  @State private editing: boolean = false;
  @State private grid: boolean = false;
  @State private selected: string[] = [];
  @State private opened: string = '';
  @State private contextId: string = '';
  @State private pendingDeletion: string[] = [];

  aboutToAppear(): void {
    this.items = this.config.items;
    this.pinned = this.items.filter((item: JobsMessageItem) => item.pinned).map((item: JobsMessageItem) => item.id);
    this.grid = this.config.opensGrid;
  }

  private ordered(): JobsMessageItem[] {
    return this.items.filter((item: JobsMessageItem) => this.pinned.includes(item.id))
      .concat(this.items.filter((item: JobsMessageItem) => !this.pinned.includes(item.id)));
  }

  private toggleSelection(id: string): void {
    this.selected = this.selected.includes(id) ? this.selected.filter((value: string) => value !== id) :
      [...this.selected, id];
  }

  private togglePin(id: string): void {
    this.pinned = this.pinned.includes(id) ? this.pinned.filter((value: string) => value !== id) : [...this.pinned, id];
    this.contextId = '';
  }

  private actions(item: JobsMessageItem): JobsMessageAction[] {
    return item.swipeActions?.(item) ?? [
      new JobsMessageAction(this.localize('删除'), '#B82432', () => { this.pendingDeletion = [item.id]; })
    ];
  }

  private finishDelete(confirmed: boolean): void {
    const ids = this.pendingDeletion;
    this.pendingDeletion = [];
    if (!confirmed) return;
    const proposed = this.items.filter((item: JobsMessageItem) => ids.includes(item.id));
    const removed = this.config.onDelete?.(proposed) ?? ids;
    const accepted = ids.filter((id: string) => removed.includes(id));
    this.items = this.items.filter((item: JobsMessageItem) => !accepted.includes(item.id));
    this.pinned = this.pinned.filter((id: string) => !accepted.includes(id));
    this.selected = this.selected.filter((id: string) => !accepted.includes(id));
  }

  @Builder
  private tools() {
    Row({ space: 8 }) {
      Button({ type: ButtonType.Normal }) {
        SymbolGlyph(this.editing ? $r('sys.symbol.checkmark') : $r('sys.symbol.square_and_pencil')).fontSize(24)
          .fontColor([this.theme.accent]);
      }.backgroundColor(Color.Transparent).width(44).height(44).enabled(this.items.length > 0 || this.editing)
        .accessibilityText(this.localize(this.editing ? '完成' : '编辑')).onClick(() => {
          this.editing = !this.editing;
          this.selected = [];
          this.opened = '';
        });
      Text(this.title).fontColor(this.theme.text).fontSize(18).fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center).maxLines(2).layoutWeight(1);
      Button({ type: ButtonType.Normal }) {
        SymbolGlyph(this.grid ? $r('sys.symbol.list_bullet') : $r('sys.symbol.square_grid_2x2')).fontSize(22)
          .fontColor([this.theme.accent]);
      }.backgroundColor(Color.Transparent).width(44).height(44)
        .accessibilityText(this.localize(this.grid ? '列表' : '网格')).onClick(() => {
          this.grid = !this.grid;
          this.opened = '';
        });
      Button({ type: ButtonType.Normal }) {
        SymbolGlyph($r('sys.symbol.trash')).fontSize(23).fontColor([this.theme.danger]);
      }.backgroundColor(Color.Transparent).width(44).height(44).enabled(this.editing && this.selected.length > 0)
        .opacity(this.selected.length === 0 ? 0.35 : 1)
        .accessibilityText(this.localize('删除')).onClick(() => { this.pendingDeletion = [...this.selected]; });
    }.width('100%').padding({ left: 8, right: 8 });
  }

  @Builder
  private message(item: JobsMessageItem) {
    if (this.usesCustomRow) {
      this.rowContent(item);
    } else {
      Column({ space: 4 }) {
        Text((this.pinned.includes(item.id) ? '↑ ' : '') + item.title).fontSize(16)
          .fontColor(this.theme.text).fontWeight(FontWeight.Medium).maxLines(2);
        if (item.subtitle) {
          Text(item.subtitle).fontSize(14).fontColor(this.theme.muted).maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        if (item.time) Text(item.time).fontSize(12).fontColor(this.theme.muted);
      }.width('100%').alignItems(HorizontalAlign.Start);
    }
  }

  @Builder
  private row(item: JobsMessageItem) {
    Row() {
      Row({ space: 8 }) {
        if (this.editing) {
          Button({ type: ButtonType.Normal }) {
            if (this.usesCustomSelection) {
              this.selectionContent(item, this.selected.includes(item.id));
            } else {
              Row() {
                if (this.selected.includes(item.id)) {
                  SymbolGlyph($r('sys.symbol.checkmark')).fontSize(16).fontColor(['#24854B']);
                }
              }.width(22).height(22).justifyContent(FlexAlign.Center)
                .border({ width: 2, color: this.selected.includes(item.id) ? '#24854B' : this.theme.muted, radius: 4 });
            }
          }.width(44).height(44).padding(0).backgroundColor(Color.Transparent)
            .accessibilityText(this.localize(this.selected.includes(item.id) ? '取消选择' : '选择'))
            .onClick(() => this.toggleSelection(item.id));
        }
        Column() { this.message(item); }.layoutWeight(1);
      }.layoutWeight(1).height('100%').padding({ left: 12, right: 12 })
        .onClick(() => {
          if (this.editing) this.toggleSelection(item.id);
          else if (this.opened) this.opened = '';
          else item.tap();
        })
        .gesture(GestureGroup(GestureMode.Exclusive,
          PanGesture({ direction: PanDirection.Horizontal }).onActionEnd((event: GestureEvent) => {
            if (this.editing) return;
            if (event.offsetX < -22 && this.actions(item).length > 0) this.opened = item.id;
            else if (event.offsetX > 22 && this.opened === item.id) this.opened = '';
          }),
          LongPressGesture({ duration: 450 }).onAction(() => {
            if (!this.editing && this.config.allowsContextMenu) {
              this.opened = '';
              this.contextId = item.id;
            }
          })
        ));
      if (!this.editing && this.opened === item.id) {
        Scroll() {
          Row({ space: 2 }) {
            ForEach(this.actions(item), (action: JobsMessageAction) => {
              Button(action.title, { type: ButtonType.Normal }).fontSize(14).height('100%').constraintSize({ minWidth: 70 })
                .backgroundColor(action.color).fontColor(Color.White).onClick(() => {
                  this.opened = '';
                  action.run();
                });
            });
          }.height('100%');
        }.width(this.grid ? '48%' : '58%').height('100%').scrollable(ScrollDirection.Horizontal);
      }
    }.width('100%').height(this.grid ? 108 : 82).borderRadius(12).clip(true).backgroundColor(this.theme.surface);
  }

  @Builder
  private contextPanel() {
    Column({ space: 8 }) {
      Button(this.localize(this.pinned.includes(this.contextId) ? '取消置顶' : '置顶'))
        .width('100%').height(44).onClick(() => this.togglePin(this.contextId));
      Button(this.localize('删除')).width('100%').height(44).backgroundColor('#B82432').fontColor(Color.White)
        .onClick(() => {
          this.pendingDeletion = [this.contextId];
          this.contextId = '';
        });
      Button(this.localize('取消')).width('100%').height(44).backgroundColor(this.theme.surface).fontColor(this.theme.text)
        .onClick(() => { this.contextId = ''; });
    }.width('84%').constraintSize({ maxWidth: 360 }).padding(16).borderRadius(16).backgroundColor(this.theme.raised);
  }

  @Builder
  private confirmationPanel() {
    Column({ space: 16 }) {
      Text(this.localize('确认删除选中的记录？')).fontColor(this.theme.text).fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center).width('100%');
      Row({ space: 10 }) {
        Button(this.localize('删除')).fontColor(Color.White).backgroundColor('#B82432').height(46).layoutWeight(1)
          .onClick(() => this.finishDelete(true));
        Button(this.localize('取消')).fontColor(this.theme.text).backgroundColor(this.theme.surface).height(46)
          .layoutWeight(1).onClick(() => this.finishDelete(false));
      }.width('100%');
    }.width('84%').constraintSize({ maxWidth: 360 }).padding(16).borderRadius(16).backgroundColor(this.theme.raised);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column({ space: 6 }) {
        this.tools();
        if (this.items.length === 0) {
          Text(this.localize('暂无数据')).fontColor(this.theme.muted).textAlign(TextAlign.Center)
            .width('100%').layoutWeight(1);
        } else if (this.grid) {
          Grid() {
            ForEach(this.ordered(), (item: JobsMessageItem) => {
              GridItem() { this.row(item); }
            }, (item: JobsMessageItem) => item.id);
          }.columnsTemplate('1fr 1fr').rowsGap(8).columnsGap(8).width('100%').padding(12).layoutWeight(1);
        } else {
          List({ space: 8 }) {
            ForEach(this.ordered(), (item: JobsMessageItem) => {
              ListItem() { this.row(item); }
            }, (item: JobsMessageItem) => item.id);
          }.width('100%').padding({ left: 12, right: 12, bottom: 12 }).layoutWeight(1)
            .nestedScroll({ scrollForward: NestedScrollMode.PARENT_FIRST, scrollBackward: NestedScrollMode.SELF_FIRST });
        }
      }.width('100%').height('100%').backgroundColor(this.theme.background);
      if (this.contextId || this.pendingDeletion.length > 0) {
        Row().width('100%').height('100%').backgroundColor(this.theme.overlay).onClick(() => {
          this.contextId = '';
          this.finishDelete(false);
        });
        if (this.pendingDeletion.length > 0) this.confirmationPanel();
        else this.contextPanel();
      }
    }.width('100%').height('100%');
  }
}
