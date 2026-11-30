import { common } from '@kit.AbilityKit';
import { deviceInfo, pasteboard } from '@kit.BasicServicesKit';
import {
  CatalogEntry, CatalogStore, DemoPreferences, LanguageOption, Palette, effectiveLanguage, languageOptions,
  implementedKind, nextTheme, paletteFor
} from 'jobs_demo';
import { DemoLabs } from '../ui/DemoLabs';
import { ProfileInteractionsLab } from '../ui/ProfileInteractionsLab';
import { NetworkLab } from '../ui/NetworkLab';
import { TimerCenter } from '../ui/TimerCenter';
import { MessageLab } from '../ui/MessageLab';
import { JobsMessageItem } from 'jobs_advanced_messages';

const home: string = '@home';
const search: string = '@search';
const settings: string = '@settings';
const ordinaryMessages: string = '@ordinaryMessages';
const messageDetail: string = '@messageDetail';
const messageDemoId: string = 'MessageListDemoVC';

@Entry
@Component
struct Index {
  @StorageProp('jobsDemo.systemDark') systemDark: boolean = false;
  @StorageProp('jobsDemo.systemLanguage') systemLanguage: string = 'zh-Hans';
  @State private groups: CatalogEntry[] = [];
  @State private trail: string[] = [home];
  @State private theme: string = 'system';
  @State private locale: string = 'system';
  @State private menu: string = '';
  @State private drawer: boolean = false;
  @State private splash: boolean = false;
  @State private showSplash: boolean = true;
  @State private showClock: boolean = true;
  @State private collapseOnReturn: boolean = true;
  @State private returnToTop: boolean = true;
  @State private pinned: string[] = [];
  @State private expanded: string[] = [];
  @State private recent: string[] = [];
  @State private history: string[] = [];
  @State private query: string = '';
  @State private clock: string = '';
  @State private world: boolean = false;
  @State private startDate: string = '';
  @State private status: string = '';
  @State private selectedMessage: JobsMessageItem | undefined = undefined;
  private store?: CatalogStore;
  private preferences?: DemoPreferences;
  private readonly homeScroller: Scroller = new Scroller();
  private clockInterval: number = -1;
  private splashTimeout: number = -1;

  aboutToAppear(): void {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.store = new CatalogStore(context);
      this.preferences = new DemoPreferences(context);
      this.groups = this.store.groups;
      this.expanded = this.groups.slice(0, 1).map(group => group.id);
      this.theme = this.preferences.string('theme', 'system');
      this.locale = this.preferences.string('language', 'system');
      this.pinned = this.preferences.list('pinned');
      this.recent = this.preferences.list('recent');
      this.history = this.preferences.list('history');
      this.showSplash = this.preferences.flag('splash');
      this.showClock = this.preferences.flag('clock');
      this.collapseOnReturn = this.preferences.flag('collapse');
      this.returnToTop = this.preferences.flag('top');
      this.startDate = this.preferences.string('installDate');
      if (!this.startDate) {
        this.startDate = new Date().toISOString().slice(0, 10);
        this.preferences.save('installDate', this.startDate);
      }
      this.splash = this.showSplash;
      if (this.splash) this.splashTimeout = setTimeout(() => { this.splash = false; }, 1650);
      this.updateClock();
      this.clockInterval = setInterval(() => this.updateClock(), 1000);
    } catch {
      this.status = '功能目录读取失败';
    }
  }

  aboutToDisappear(): void {
    clearInterval(this.clockInterval);
    clearTimeout(this.splashTimeout);
  }

  onBackPress(): boolean {
    if (this.splash) {
      this.splash = false;
      return true;
    }
    if (this.menu) {
      this.menu = '';
      return true;
    }
    if (this.drawer) {
      this.drawer = false;
      return true;
    }
    if (this.trail.length > 1) {
      this.goBack();
      return true;
    }
    return false;
  }

  private mode(): string {
    return this.trail[this.trail.length - 1];
  }

  private color(): Palette {
    return paletteFor(this.theme, this.systemDark);
  }

  private language(): string {
    return effectiveLanguage(this.locale, this.systemLanguage);
  }

  private text(value: string): string {
    return this.store?.translate(value, this.language()) ?? value;
  }

  private currentEntry(): CatalogEntry | undefined {
    return this.store?.find(this.mode());
  }

  private heading(): string {
    if (this.mode() === home) return this.text('功能实验室');
    if (this.mode() === search) return this.text('搜索');
    if (this.mode() === settings) return this.text('设置');
    if (this.mode() === ordinaryMessages) return this.text('一般站内信消息');
    if (this.mode() === messageDetail) return this.selectedMessage?.title ?? this.text('消息');
    return this.text(this.currentEntry()?.title ?? 'Demo');
  }

  private goto(route: string): void {
    this.drawer = false;
    this.menu = '';
    this.trail = [...this.trail, route];
  }

  private goBack(): void {
    this.menu = '';
    this.drawer = false;
    if (this.trail.length < 2) return;
    this.trail = this.trail.slice(0, this.trail.length - 1);
    if (this.mode() === home) {
      if (this.collapseOnReturn) this.expanded = [];
      if (this.returnToTop) this.homeScroller.scrollEdge(Edge.Top);
    }
  }

  private openEntry(id: string): void {
    if (this.mode() === search && this.query.trim()) this.rememberSearch();
    this.recent = this.preferences?.touchList('recent', id) ?? this.recent;
    this.goto(id);
  }

  private rememberSearch(): void {
    const term = this.query.trim();
    if (term) this.history = this.preferences?.touchList('history', term, 20) ?? this.history;
  }

  private sortedGroups(): CatalogEntry[] {
    const first = this.pinned.map(id => this.store?.find(id)).filter(entry => entry !== undefined) as CatalogEntry[];
    return first.concat(this.groups.filter(entry => !this.pinned.includes(entry.id)));
  }

  private toggleGroup(id: string): void {
    this.expanded = this.expanded.includes(id) ? this.expanded.filter(item => item !== id) : [...this.expanded, id];
  }

  private togglePin(id: string): void {
    this.pinned = this.pinned.includes(id) ? this.pinned.filter(item => item !== id) : [...this.pinned, id];
    this.preferences?.saveList('pinned', this.pinned);
  }

  private updateClock(): void {
    this.clock = new Date().toLocaleTimeString();
  }

  private setTheme(value: string): void {
    this.theme = value;
    this.preferences?.save('theme', value);
    this.menu = '';
  }

  private themeLabel(theme: string): string {
    if (theme === 'dark') return this.text('黑夜');
    if (theme === 'light') return this.text('白天');
    return this.text('跟随系统');
  }

  private languageLabel(): string {
    const option = languageOptions.find(item => item.id === this.locale);
    if (!option || option.id === 'system') return this.text('跟随系统');
    return option.flag + ' ' + option.name;
  }

  private setLanguage(value: string): void {
    this.locale = value;
    this.preferences?.save('language', value);
    this.menu = '';
  }

  private copyDevice(): void {
    const value = ['HarmonyOS', deviceInfo.manufacture, deviceInfo.productModel, deviceInfo.osFullName].join(' · ');
    try {
      pasteboard.getSystemPasteboard().setDataSync(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, value));
      this.status = this.text('已复制');
    } catch {
      this.status = this.text('复制失败');
    }
  }

  @Builder
  private header() {
    Row({ space: 5 }) {
      if (this.mode() === home) {
        Image($rawfile('jobs_logo.png')).width(35).height(35).borderRadius(9).alt('Jobs');
      } else {
        Button('‹', { type: ButtonType.Normal })
          .width(42).height(44).padding(0).fontSize(28).backgroundColor(this.color().surface).fontColor(this.color().accent)
          .borderRadius(10).accessibilityText(this.text('返回')).onClick(() => this.goBack());
      }
      Column({ space: 3 }) {
        Text(this.heading()).fontSize(this.mode() === home ? 20 : 18).fontWeight(FontWeight.Bold)
          .fontColor(this.color().text).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
        if (this.currentEntry()?.subtitle) {
          Text(this.text(this.currentEntry()?.subtitle ?? '')).fontColor(this.color().muted).fontSize(11)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
        }
      }.layoutWeight(1).alignItems(HorizontalAlign.Start);
      if (this.mode() === home) {
        Button('⌕', { type: ButtonType.Normal }).width(42).height(44).padding(0).borderRadius(10)
          .fontSize(23).fontColor(this.color().accent).backgroundColor(this.color().surface)
          .accessibilityText(this.text('搜索')).onClick(() => this.goto(search));
        Button('◐', { type: ButtonType.Normal }).width(42).height(44).padding(0).borderRadius(10)
          .fontSize(21).fontColor(this.color().accent).backgroundColor(this.color().surface)
          .accessibilityText(this.text('主题')).onClick(() => { this.menu = this.menu === 'theme' ? '' : 'theme'; });
        Button('🌐', { type: ButtonType.Normal }).width(42).height(44).padding(0).borderRadius(10)
          .fontSize(16).fontColor(this.color().accent).backgroundColor(this.color().surface)
          .accessibilityText(this.text('语言')).onClick(() => { this.menu = this.menu === 'language' ? '' : 'language'; });
        Button('☰', { type: ButtonType.Normal }).width(42).height(44).padding(0).borderRadius(10)
          .fontSize(18).fontColor(this.color().accent).backgroundColor(this.color().surface)
          .accessibilityText(this.text('侧边栏')).onClick(() => { this.menu = ''; this.drawer = true; });
      }
    }.width('100%').padding({ left: 14, right: 14, top: 10, bottom: 10 }).backgroundColor(this.color().background);
  }

  @Builder
  private choice(name: string, selected: boolean, action: () => void) {
    Button({ type: ButtonType.Normal }) {
      Row() {
        Text(name).fontSize(15).fontColor(this.color().text).layoutWeight(1).maxLines(1);
        if (selected) Text('✓').fontSize(17).fontColor(this.color().accent);
      }.width('100%');
    }.height(44).width('100%').padding({ left: 13, right: 13 })
      .backgroundColor(selected ? this.color().surface : this.color().raised).onClick(action);
  }

  @Builder
  private selector() {
    Row() {
      Scroll() {
        Column() {
          if (this.menu === 'theme') {
            ForEach(['system', 'light', 'dark'], (theme: string) => {
              this.choice(this.themeLabel(theme), this.theme === theme, () => this.setTheme(theme));
            }, (theme: string) => theme);
          } else {
            ForEach(languageOptions, (option: LanguageOption) => {
              this.choice(option.flag + ' ' + (option.id === 'system' ? this.text(option.name) : option.name),
                this.locale === option.id, () => this.setLanguage(option.id));
            }, (option: LanguageOption) => option.id);
          }
        }.width('100%');
      }.width(218).constraintSize({ maxHeight: 280 }).borderRadius(12)
        .backgroundColor(this.color().raised).border({ width: 1, color: this.color().border });
    }.width('100%').justifyContent(FlexAlign.End).padding({ right: this.menu === 'theme' ? 101 : 55 });
  }

  @Builder
  private entryRow(entry: CatalogEntry) {
    Button({ type: ButtonType.Normal }) {
      Row({ space: 10 }) {
        Text('▦').fontSize(16).fontColor(this.color().accent).width(22);
        Column({ space: 4 }) {
          Text(this.text(entry.title)).fontSize(15).fontWeight(FontWeight.Medium).fontColor(this.color().text)
            .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
          if (entry.subtitle) {
            Text(this.text(entry.subtitle)).fontSize(11).fontColor(this.color().muted)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
          }
        }.layoutWeight(1).alignItems(HorizontalAlign.Start);
        Text('›').fontSize(22).fontColor(this.color().muted);
      }.width('100%').alignItems(VerticalAlign.Center);
    }.width('100%').padding({ left: 14, right: 12, top: 11, bottom: 11 })
      .backgroundColor(this.color().raised).borderRadius(9).onClick(() => this.openEntry(entry.id));
  }

  @Builder
  private group(entry: CatalogEntry, index: number) {
    Column({ space: 1 }) {
      Row({ space: 5 }) {
        Button({ type: ButtonType.Normal }) {
          Row({ space: 9 }) {
            Text(String(index + 1).padStart(2, '0')).fontWeight(FontWeight.Bold).fontSize(13)
              .fontColor(this.color().accent).width(27);
            Column({ space: 3 }) {
              Text(this.text(entry.title)).fontSize(15).fontWeight(FontWeight.Bold).fontColor(this.color().text)
                .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
              Text(String(entry.children?.length ?? 0) + ' Demo').fontSize(11).fontColor(this.color().muted).width('100%');
            }.layoutWeight(1).alignItems(HorizontalAlign.Start);
            Text(this.expanded.includes(entry.id) ? '⌄' : '›').fontSize(21).fontColor(this.color().muted);
          }.width('100%');
        }.layoutWeight(1).height(56).padding({ left: 11, right: 8 }).backgroundColor(this.color().surface)
          .onClick(() => this.toggleGroup(entry.id));
        Button(this.pinned.includes(entry.id) ? '★' : '☆', { type: ButtonType.Normal })
          .width(40).height(44).padding(0).backgroundColor(this.color().surface)
          .fontSize(19).fontColor(this.color().accent).accessibilityText(this.text(this.pinned.includes(entry.id) ? '取消置顶' : '置顶'))
          .onClick(() => this.togglePin(entry.id));
      }.width('100%').padding({ right: 5 });
      if (this.expanded.includes(entry.id)) {
        ForEach(entry.children ?? [], (child: CatalogEntry) => this.entryRow(child), (child: CatalogEntry) => child.id);
      }
    }.width('100%').backgroundColor(this.color().surface).borderRadius(13).clip(true)
      .border({ width: 1, color: this.color().border });
  }

  @Builder
  private homePage() {
    Column({ space: 9 }) {
      if (this.showClock) {
        Row() {
          Text(this.clock).fontSize(14).fontWeight(FontWeight.Medium).fontColor(this.color().muted);
          Text(this.text('世界时钟')).fontSize(13).fontColor(this.color().accent);
        }.width('100%').justifyContent(FlexAlign.SpaceBetween).padding({ left: 17, right: 17 })
          .onClick(() => { this.drawer = true; this.world = true; });
      }
      List({ space: 9, scroller: this.homeScroller }) {
        ForEach(this.sortedGroups(), (entry: CatalogEntry, index: number) => {
          ListItem() { this.group(entry, index); }
        }, (entry: CatalogEntry) => entry.id);
      }.width('100%').layoutWeight(1).padding({ left: 14, right: 14, bottom: 15 });
    }.width('100%').layoutWeight(1);
  }

  @Builder
  private searchPage() {
    Column({ space: 10 }) {
      TextInput({ text: this.query, placeholder: this.text('搜索功能、Demo 或类名') })
        .height(45).width('100%').backgroundColor(this.color().surface).fontColor(this.color().text)
        .placeholderColor(this.color().muted).enterKeyType(EnterKeyType.Search)
        .onChange(value => { this.query = value; }).onSubmit(() => this.rememberSearch());
      List({ space: 6 }) {
        if (this.query.trim()) {
          ForEach(this.store?.search(this.query, this.language()) ?? [], (entry: CatalogEntry) => {
            ListItem() { this.entryRow(entry); }
          }, (entry: CatalogEntry) => entry.id);
          if (!(this.store?.search(this.query, this.language()).length)) {
            ListItem() { Text(this.text('暂无数据')).padding(14).fontColor(this.color().muted); }
          }
        } else {
          ListItem() {
            Row() {
              Text(this.text('搜索历史')).fontColor(this.color().text).fontWeight(FontWeight.Bold).layoutWeight(1);
              if (this.history.length > 0) {
                Button(this.text('清空'), { type: ButtonType.Normal }).height(42).backgroundColor(this.color().surface)
                  .fontColor(this.color().accent).onClick(() => {
                    this.history = [];
                    this.preferences?.saveList('history', []);
                  });
              }
            }.width('100%');
          }
          ForEach(this.history, (term: string) => {
            ListItem() { this.choice(term, false, () => { this.query = term; }); }
          }, (term: string) => term);
        }
      }.width('100%').layoutWeight(1);
    }.width('100%').layoutWeight(1).padding({ left: 14, right: 14, bottom: 12 });
  }

  @Builder
  private toggle(label: string, value: boolean, action: (value: boolean) => void) {
    Row() {
      Text(this.text(label)).fontSize(15).fontColor(this.color().text).layoutWeight(1);
      Toggle({ type: ToggleType.Switch, isOn: value }).selectedColor(this.color().accent).onChange(action)
        .accessibilityText(this.text(label));
    }.width('100%').height(55).padding({ left: 14, right: 14 }).backgroundColor(this.color().raised).borderRadius(8);
  }

  @Builder
  private settingsPage() {
    Scroll() {
      Column({ space: 8 }) {
        Row({ space: 12 }) {
          Image($rawfile('jobs_logo.png')).width(52).height(52).borderRadius(13).alt('Jobs');
          Column({ space: 7 }) {
            Text(this.text('功能实验室')).fontColor(this.color().text).fontWeight(FontWeight.Bold).fontSize(19);
            Text('HarmonyOS · 1.0.0').fontColor(this.color().muted).fontSize(13);
          }.alignItems(HorizontalAlign.Start);
        }.width('100%').padding(14).backgroundColor(this.color().surface).borderRadius(13);
        this.choice(this.text('主题切换') + ' · ' + this.themeLabel(this.theme), false, () => this.setTheme(nextTheme(this.theme)));
        this.choice(this.text('语言') + ' · ' + this.languageLabel(), false, () => {
          this.menu = this.menu === 'settingsLanguage' ? '' : 'settingsLanguage';
        });
        if (this.menu === 'settingsLanguage') {
          ForEach(languageOptions, (option: LanguageOption) => {
            this.choice(option.flag + ' ' + (option.id === 'system' ? this.text(option.name) : option.name),
              this.locale === option.id, () => this.setLanguage(option.id));
          }, (option: LanguageOption) => option.id);
        }
        this.toggle('显示悬浮时钟', this.showClock, value => { this.showClock = value; this.preferences?.save('clock', value); });
        this.toggle('启动时显示开屏', this.showSplash, value => { this.showSplash = value; this.preferences?.save('splash', value); });
        this.toggle('返回时收起分组', this.collapseOnReturn, value => { this.collapseOnReturn = value; this.preferences?.save('collapse', value); });
        this.toggle('返回时回到顶部', this.returnToTop, value => { this.returnToTop = value; this.preferences?.save('top', value); });
        Text(this.text('安装时间') + ' · ' + this.startDate).fontSize(12).fontColor(this.color().muted).padding(10);
      }.width('100%').alignItems(HorizontalAlign.Start).padding(14);
    }.width('100%').layoutWeight(1);
  }

  @Builder
  private detailPage() {
    if ((this.currentEntry()?.children?.length ?? 0) > 0) {
      List({ space: 9 }) {
        ForEach(this.currentEntry()?.children ?? [], (entry: CatalogEntry) => {
          ListItem() { this.entryRow(entry); }
        }, (entry: CatalogEntry) => entry.id);
      }.width('100%').padding(14).layoutWeight(1);
    } else if (this.currentEntry()) {
      ForEach([this.mode()], (id: string) => {
        if (id === messageDemoId) {
          MessageLab({
            palette: this.color(), localize: (label: string) => this.text(label),
            openOrdinary: () => this.goto(ordinaryMessages)
          });
        } else if (id === 'JobsAvatarHistoryDemoVC' || id === 'JobsAppDoorDemoVC') {
          ProfileInteractionsLab({ demoId: id, palette: this.color(), localize: (label: string) => this.text(label) });
        } else if (implementedKind(id) === 'network') {
          NetworkLab({ demoId: id, palette: this.color() });
        } else if (implementedKind(id) === 'tasks') {
          TimerCenter({ demoId: id, palette: this.color() });
        } else {
          DemoLabs({ demoId: id, palette: this.color(), preferences: this.preferences });
        }
      }, (id: string) => id);
    }
  }

  @Builder
  private drawerPanel() {
    Stack({ alignContent: Alignment.End }) {
      Row().width('100%').height('100%').backgroundColor(this.color().overlay).onClick(() => { this.drawer = false; });
      Scroll() {
        Column({ space: 9 }) {
          Row({ space: 9 }) {
            Image($rawfile('jobs_logo.png')).width(42).height(42).borderRadius(9).alt('Jobs');
            Text(this.text('功能实验室')).fontSize(19).fontWeight(FontWeight.Bold).fontColor(this.color().text).layoutWeight(1);
            Button('×', { type: ButtonType.Normal }).width(42).height(44).padding(0).fontSize(24)
              .fontColor(this.color().accent).backgroundColor(this.color().surface).onClick(() => { this.drawer = false; });
          }.width('100%');
          this.choice(this.text('设置'), false, () => this.goto(settings));
          this.choice(this.text('搜索'), false, () => this.goto(search));
          this.choice(this.text('复制设备信息'), false, () => this.copyDevice());
          if (this.status) Text(this.status).fontSize(12).fontColor(this.color().muted);
          this.choice(this.text('世界时钟') + ' · ' + this.clock, this.world, () => { this.world = !this.world; });
          if (this.world) {
            Text(new Date().toUTCString()).fontSize(13).fontColor(this.color().muted).padding({ left: 13 });
          }
          Text(this.text('最近访问')).fontSize(15).fontWeight(FontWeight.Bold).fontColor(this.color().text).padding({ top: 8 });
          ForEach(this.recent, (id: string) => {
            this.choice(this.text(this.store?.find(id)?.title ?? id), false, () => this.openEntry(id));
          }, (id: string) => id);
        }.width('100%').alignItems(HorizontalAlign.Start).padding(15);
      }.height('100%').width('86%').constraintSize({ maxWidth: 390 }).backgroundColor(this.color().raised);
    }.width('100%').height('100%');
  }

  @Builder
  private splashPage() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image($rawfile('jobs_splash.jpg')).width('100%').height('100%').objectFit(ImageFit.Cover).alt('Jobs');
      Button(this.text('跳过'), { type: ButtonType.Normal }).height(44).fontColor(this.color().text)
        .backgroundColor(this.color().raised).borderRadius(14).margin(16).onClick(() => { this.splash = false; });
    }.width('100%').height('100%');
  }

  build() {
    Stack() {
      Column() {
        this.header();
        if (this.mode() === home && this.menu) this.selector();
        if (this.mode() === home) this.homePage();
        else if (this.mode() === search) this.searchPage();
        else if (this.mode() === settings) this.settingsPage();
        else if (this.mode() === ordinaryMessages) {
          MessageLab({
            ordinary: true, palette: this.color(), localize: (label: string) => this.text(label),
            openDetail: (item: JobsMessageItem) => {
              this.selectedMessage = item;
              this.goto(messageDetail);
            }
          });
        } else if (this.mode() === messageDetail && this.selectedMessage) {
          Column({ space: 10 }) {
            Text(this.selectedMessage.time).fontSize(14).fontColor(this.color().muted);
            Text(this.selectedMessage.subtitle).fontSize(16).fontColor(this.color().text);
          }.width('100%').alignItems(HorizontalAlign.Start).padding(16);
        } else this.detailPage();
      }.width('100%').height('100%').backgroundColor(this.color().background);
      if (this.drawer) this.drawerPanel();
      if (this.splash) this.splashPage();
    }.width('100%').height('100%').backgroundColor(this.color().background);
  }
}
