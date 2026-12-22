import { common } from '@kit.AbilityKit';
import { deviceInfo, pasteboard, systemDateTime } from '@kit.BasicServicesKit';
import {
  CatalogEntry, CatalogStore, DemoPreferences, LanguageOption, Palette, effectiveLanguage, languageOptions,
  implementedKind, nextTheme, paletteFor
} from 'jobs_demo';
import { DemoLabs } from '../ui/Sections/shared/DemoLabs';
import { CatalogLabel } from '../ui/CatalogLabel';
import { SettingsRow } from '../ui/SettingsRow';
import { ProfileInteractionsLab } from '../ui/Sections/shared/ProfileInteractionsLab';
import { NetworkLab } from '../ui/Sections/networking/NetworkLab';
import { TimerCenter } from '../ui/Sections/timers/TimerCenter';
import { MessageLab } from '../ui/Sections/feature-pages/MessageLab';
import { JobsMessageItem } from 'jobs_advanced_messages';
import { JobsRemoteKitsLab } from '../ui/Sections/live-media/JobsRemoteKitsLab';
import { MobileDatabaseLab } from '../ui/Sections/database/MobileDatabaseLab';
import { GridLab } from '../ui/Sections/basic-navigation/GridLab';

const home: string = '@home';
const search: string = '@search';
const settings: string = '@settings';
const worldClock: string = '@worldClock';
const recentDemos: string = '@recentDemos';
const userInfo: string = '@userInfo';
const crashLog: string = '@crashLog';
const ordinaryMessages: string = '@ordinaryMessages';
const messageDetail: string = '@messageDetail';
const messageDemoId: string = 'MessageListDemoVC';
const microAppDemoId: string = 'JobsMicroApplicationDemoVC';
const textStrategies: string[] = ['一般模式', '省略号模式', '缩小字体模式', '连续跑马灯', '左右来回滚动'];
const pinnedGroupId: string = '@pinned';

interface WorldTimeZone {
  name: string;
  zone: string;
  abbreviation: string;
}

const worldTimeZones: WorldTimeZone[] = [
  { name: '北京', zone: 'Asia/Shanghai', abbreviation: 'CST' },
  { name: '东京', zone: 'Asia/Tokyo', abbreviation: 'JST' },
  { name: '新加坡', zone: 'Asia/Singapore', abbreviation: 'SGT' },
  { name: '伦敦', zone: 'Europe/London', abbreviation: 'GMT/BST' },
  { name: '巴黎', zone: 'Europe/Paris', abbreviation: 'CET/CEST' },
  { name: '纽约', zone: 'America/New_York', abbreviation: 'EST/EDT' },
  { name: '洛杉矶', zone: 'America/Los_Angeles', abbreviation: 'PST/PDT' },
  { name: '悉尼', zone: 'Australia/Sydney', abbreviation: 'AEST/AEDT' }
];

@Entry
@Component
struct Index {
  @StorageProp('jobsDemo.systemDark') systemDark: boolean = false;
  @StorageProp('jobsDemo.systemLanguage') systemLanguage: string = 'zh-Hans';
  @StorageProp('jobsDemo.coverageRoute') @Watch('applyCoverageRoute') coverageRoute: string = '';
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
  @State private pinnedDemos: string[] = [];
  @State private expanded: string[] = [];
  @State private recent: string[] = [];
  @State private history: string[] = [];
  @State private query: string = '';
  @State private clock: string = '';
  @State private now: number = Date.now();
  @State private clock12Hour: boolean = false;
  @State private drawerFollowsContent: boolean = true;
  @State private tabBarEntry: boolean = false;
  @State private activeTab: string = home;
  @State private releaseTips: boolean = true;
  @State private textStrategy: string = '连续跑马灯';
  @State private settingsSections: string[] = [];
  @State private screenWidth: number = 360;
  @State private screenHeight: number = 720;
  @State private clockX: number = 72;
  @State private clockY: number = 92;
  @State private spinCount: number = 0;
  @State private spinPlaying: boolean = true;
  @State private fusePressed: boolean = false;
  @State private startDate: string = '';
  @State private status: string = '';
  @State private selectedMessage: JobsMessageItem | undefined = undefined;
  private store?: CatalogStore;
  private preferences?: DemoPreferences;
  private readonly homeScroller: Scroller = new Scroller();
  private readonly searchScroller: Scroller = new Scroller();
  private clockInterval: number = -1;
  private splashTimeout: number = -1;
  private clockStartX: number = 72;
  private clockStartY: number = 92;
  private clockFinger: number = -1;
  private clockDownX: number = 0;
  private clockDownY: number = 0;
  private clockDownTime: number = 0;
  private clockMoved: boolean = false;
  private clockDragging: boolean = false;
  private homeOffset: number = 0;
  private homeAtEnd: boolean = false;
  private pendingHomeRestore: boolean = false;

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
      this.pinnedDemos = this.preferences.list('pinnedDemos');
      if (this.pinnedDemos.length) this.expanded = [pinnedGroupId, ...this.expanded];
      this.recent = this.preferences.list('recent');
      this.history = this.preferences.list('history');
      this.showSplash = this.preferences.flag('splash');
      this.showClock = this.preferences.flag('clock');
      this.collapseOnReturn = this.preferences.flag('collapse');
      this.returnToTop = this.preferences.flag('top');
      this.clock12Hour = this.preferences.flag('clock12Hour', false);
      this.drawerFollowsContent = this.preferences.flag('drawerFollowsContent');
      this.tabBarEntry = this.preferences.flag('tabBarEntry', false);
      this.releaseTips = this.preferences.flag('releaseTips');
      this.textStrategy = this.preferences.string('textStrategy', '连续跑马灯');
      this.startDate = this.preferences.string('installDate');
      if (!this.startDate) {
        this.startDate = new Date().toISOString().slice(0, 10);
        this.preferences.save('installDate', this.startDate);
      }
      this.splash = this.showSplash;
      if (this.splash) this.splashTimeout = setTimeout(() => { this.splash = false; }, 1650);
      this.updateClock();
      this.clockInterval = setInterval(() => this.updateClock(), 1000);
      this.applyCoverageRoute();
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
      this.toggleDrawer(false);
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

  private applyCoverageRoute(): void {
    if (!this.coverageRoute || !this.store?.find(this.coverageRoute)) return;
    clearTimeout(this.splashTimeout);
    this.splash = false;
    this.drawer = false;
    this.menu = '';
    this.activeTab = home;
    this.trail = [home, this.coverageRoute];
    AppStorage.set('jobsDemo.coverageRoute', '');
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
    if (this.mode() === worldClock) return this.text('世界时钟');
    if (this.mode() === recentDemos) return this.text('最近使用');
    if (this.mode() === userInfo) return this.text('用户信息');
    if (this.mode() === crashLog) return this.text('崩溃日志');
    if (this.mode() === ordinaryMessages) return this.text('一般站内信消息');
    if (this.mode() === messageDetail) return this.selectedMessage?.title ?? this.text('消息');
    if (this.mode() === microAppDemoId) return this.text('微应用 / Native-JS Bridge');
    return this.text(this.currentEntry()?.title ?? 'Demo');
  }

  private goto(route: string): void {
    if (this.mode() === home && this.activeTab === home && !this.drawer) {
      this.homeOffset = this.homeScroller.currentOffset().yOffset;
    }
    this.drawer = false;
    this.menu = '';
    if (route === search) {
      this.query = '';
      setTimeout(() => {
        if (this.mode() === search) focusControl.requestFocus('jobs.search.input');
      }, 80);
    }
    this.trail = [...this.trail, route];
  }

  private goBack(): void {
    this.menu = '';
    this.drawer = false;
    if (this.trail.length < 2) return;
    const departed = this.mode();
    this.trail = this.trail.slice(0, this.trail.length - 1);
    if (this.mode() === home && this.activeTab === home) {
      if (this.store?.find(departed)) {
        if (this.collapseOnReturn) this.expanded = [];
        if (this.returnToTop) {
          this.groups = this.store?.groups ?? this.groups;
          this.homeOffset = 0;
        }
      }
      this.pendingHomeRestore = true;
    }
    if (this.releaseTips && this.store?.find(departed)) {
      this.toast(this.formatted('已退出 %@', this.text(this.store?.find(departed)?.title ?? departed)));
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
    this.pinnedDemos = this.pinnedDemos.includes(id)
      ? this.pinnedDemos.filter(item => item !== id) : [...this.pinnedDemos, id];
    this.preferences?.saveList('pinnedDemos', this.pinnedDemos);
    if (this.pinnedDemos.length && !this.expanded.includes(pinnedGroupId)) {
      this.expanded = [pinnedGroupId, ...this.expanded];
    }
  }

  private updateClock(): void {
    this.now = Date.now();
    this.clock = this.clockValue();
    if (this.spinPlaying) this.spinCount = (this.spinCount + 1) % 3600;
  }

  private clockValue(zone?: string): string {
    const date = new Date(this.now);
    try {
      return new Intl.DateTimeFormat(this.language(), {
        hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: this.clock12Hour, timeZone: zone
      }).format(date);
    } catch {
      return date.toLocaleTimeString();
    }
  }

  private toast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message });
    } catch {
      // 页面切换后当前窗口可能暂时不可提示。
    }
  }

  private toggleDrawer(visible: boolean): void {
    this.menu = '';
    this.getUIContext().animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
      this.drawer = visible;
    });
  }

  private pinnedEntries(): CatalogEntry[] {
    return this.pinnedDemos.map(id => this.store?.find(id)).filter(entry => entry !== undefined) as CatalogEntry[];
  }

  private groupRows(group: CatalogEntry, matched?: Set<string>): CatalogEntry[] {
    const entries = group.children ?? [];
    if (!matched) return entries.filter(entry => !this.pinnedDemos.includes(entry.id));
    const rows: CatalogEntry[] = [];
    entries.forEach((entry: CatalogEntry) => {
      if (matched.has(entry.id)) rows.push(entry);
      rows.push(...this.groupRows(entry, matched));
    });
    return rows;
  }

  private visibleGroups(query: string = ''): CatalogEntry[] {
    const term = query.trim().toLowerCase();
    const candidates = this.sortedGroups();
    if (!term) return candidates.filter(group => this.groupRows(group).length > 0);
    const matches = new Set((this.store?.search(term, this.language()) ?? []).map(entry => entry.id));
    return candidates.map((group: CatalogEntry): CatalogEntry => {
      const wholeGroup = this.text(group.title).toLowerCase().includes(term) || group.title.toLowerCase().includes(term);
      return {
        id: group.id,
        title: group.title,
        children: wholeGroup ? group.children : this.groupRows(group, matches)
      };
    }).filter(group => (group.children?.length ?? 0) > 0);
  }

  private groupNumber(group: CatalogEntry): string {
    if (group.id === pinnedGroupId) return '1';
    const visibleIndex = this.visibleGroups().findIndex(item => item.id === group.id);
    const homeIndex = visibleIndex >= 0 ? visibleIndex : this.sortedGroups().findIndex(item => item.id === group.id);
    return String(homeIndex + (this.pinnedDemos.length ? 2 : 1));
  }

  private toggleAllGroups(): void {
    this.expanded = this.expanded.length ? [] : this.visibleGroups().map(group => group.id);
    if (this.expanded.length && this.pinnedDemos.length) this.expanded = [pinnedGroupId, ...this.expanded];
    this.menu = '';
  }

  private confirmHistoryClear(): void {
    this.getUIContext().getPromptAction().showDialog({
      title: this.text('清空搜索历史'),
      message: this.text('确认清空搜索历史？'),
      buttons: [
        { text: this.text('取消'), color: this.color().text },
        { text: this.text('清空'), color: this.color().danger }
      ]
    }).then(result => {
      if (result.index === 1) {
        this.history = [];
        this.preferences?.saveList('history', []);
      }
    }).catch(() => {});
  }

  private formatted(key: string, value: string): string {
    return this.text(key).replace('%@', value);
  }

  private toggleLegacyGroupPin(id: string): void {
    this.pinned = this.pinned.includes(id) ? this.pinned.filter(item => item !== id) : [...this.pinned, id];
    this.preferences?.saveList('pinned', this.pinned);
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

  private demoIcon(entry: CatalogEntry): string {
    if (entry.id === 'JobsMicroApplicationDemoVC') return '▱';
    if (entry.id === 'JobsMultiSessionDemoVC') return '①';
    if (entry.id === 'JobsMPaaSDemoVC') return '⌘';
    if (entry.id === 'JobsSandboxDemoVC') return '⬡';
    if (entry.id === 'JobsPWADemoVC') return '✥';
    const icon = entry.icon ?? '';
    if (icon.includes('clock') || icon.includes('timer')) return '◷';
    if (icon.includes('cylinder')) return '▤';
    if (icon.includes('text')) return '≡';
    if (icon.includes('network') || icon.includes('globe')) return '◎';
    if (icon.includes('photo') || icon.includes('video')) return '▧';
    if (icon.includes('person')) return '♙';
    if (icon.includes('arrow')) return '↗';
    if (icon.includes('envelope')) return '✉';
    if (icon.includes('hand')) return '✋';
    if (icon.includes('chart')) return '▥';
    if (icon.includes('square')) return '▣';
    return '◇';
  }

  private demoSubtitle(entry: CatalogEntry): string {
    const subtitle = entry.subtitle ?? '';
    return subtitle === entry.swiftType || subtitle === entry.id ? '' : subtitle;
  }

  @Builder
  private navigationButton(glyph: string, label: string, id: string, action: () => void) {
    Button({ type: ButtonType.Normal }) {
      if (glyph === '⋯') {
        Text(glyph).fontSize(18).fontColor(this.color().text).textAlign(TextAlign.Center)
          .width(21).height(21).border({ width: 1.5, color: this.color().text }).borderRadius(11);
      } else {
        Text(glyph).fontSize(22).fontColor(this.color().text);
      }
    }.width(53).height(43).padding(0).borderRadius(24).backgroundColor(this.color().background)
      .border({ width: 1, color: this.color().border, radius: 24 }).id(id)
      .accessibilityText(this.text(label)).onClick(action);
  }

  @Builder
  private header() {
    Stack({ alignContent: Alignment.Center }) {
      Column({ space: 2 }) {
        if (this.mode() === home && this.activeTab === home) {
          Row({ space: 5 }) {
            Image($rawfile('jobs_logo.png')).width(20).height(20).borderRadius(5).alt('Jobs');
            Text(this.text('功能实验室')).fontSize(16).fontWeight(FontWeight.Bold)
              .fontColor(this.color().text).maxLines(1);
          }.justifyContent(FlexAlign.Center);
          Text('JobsHarmonyOSArkTSBaseConfigDemo').fontSize(10).fontColor(this.color().muted).maxLines(1);
        } else {
          Text(this.mode() === home ? this.text(this.activeTab === messageDemoId ? '消息' : '我的') : this.heading())
            .fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.color().text).textAlign(TextAlign.Center)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%')
            .id('jobs.demo.page.' + this.mode());
          if (this.mode() !== microAppDemoId && this.currentEntry()?.subtitle) {
            Text(this.text(this.currentEntry()?.subtitle ?? '')).fontSize(10).fontColor(this.color().muted)
              .textAlign(TextAlign.Center).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%');
          }
        }
      }.width('65%');
      Row() {
        if (this.mode() === home && this.activeTab === home) {
          this.navigationButton('☷', '侧滑菜单', 'jobs.root.navigationMenu', () => this.toggleDrawer(!this.drawer));
        } else if (this.mode() !== home) {
          Button('‹ ' + this.text('返回'), { type: ButtonType.Normal })
            .height(44).padding({ left: 3, right: 10 }).fontSize(15).fontColor(this.color().text)
            .backgroundColor(Color.Transparent).id('jobs.navigation.back')
            .accessibilityText(this.text('返回')).onClick(() => this.goBack());
        }
        Blank();
        if (this.mode() === home && this.activeTab === home) {
          this.navigationButton('⋯', '功能菜单', 'jobs.root.functionMenu.open', () => {
            this.menu = this.menu === 'function' ? '' : 'function';
          });
        }
      }.width('100%').height(50).padding({ left: 14, right: 14 });
    }.width('100%').height(50).backgroundColor(this.color().background);
  }

  @Builder
  private pinDemoMenu(id: string) {
    Menu() {
      MenuItem({ content: this.text(this.pinnedDemos.includes(id) ? '取消置顶' : '置顶') })
        .onClick(() => this.togglePin(id));
    }
  }

  @Builder
  private pinGroupMenu(id: string) {
    Menu() {
      if (id !== pinnedGroupId) {
        MenuItem({ content: this.text(this.pinned.includes(id) ? '取消置顶' : '置顶') })
          .onClick(() => this.toggleLegacyGroupPin(id));
      }
    }
  }

  @Builder
  private entryRow(entry: CatalogEntry, catalogStyle: boolean = false) {
    Column() {
      Button({ type: ButtonType.Normal }) {
        Row({ space: 12 }) {
          Text(this.demoIcon(entry)).fontSize(22).fontColor(this.color().accent).width(24)
            .textAlign(TextAlign.Center).accessibilityLevel('no');
          Column({ space: 3 }) {
            CatalogLabel({
              text: this.text(entry.title), strategy: this.textStrategy, foreground: this.color().text
            });
            if (this.demoSubtitle(entry)) {
              CatalogLabel({
                text: this.text(this.demoSubtitle(entry)), strategy: this.textStrategy,
                foreground: this.color().muted, labelFontSize: 12, weight: FontWeight.Regular
              });
            }
          }.layoutWeight(1).alignItems(HorizontalAlign.Start);
          Text('›').fontSize(23).fontColor(this.color().muted).opacity(0.55).accessibilityLevel('no');
        }.width('100%').alignItems(VerticalAlign.Center);
      }.width('100%').constraintSize({ minHeight: 55 }).padding({ left: 14, right: 15, top: 7, bottom: 7 })
        .backgroundColor(catalogStyle ? this.color().surface : this.color().raised).borderRadius(catalogStyle ? 0 : 10)
        .id('jobs.route.' + entry.id).accessibilityText(this.text(entry.title)).onClick(() => this.openEntry(entry.id))
        .bindContextMenu(this.pinDemoMenu(entry.id), ResponseType.LongPress);
      if (catalogStyle) {
        Divider().strokeWidth(0.5).color(this.color().border).margin({ left: 55, right: 8 });
      }
    }.width('100%');
  }

  @Builder
  private group(entry: CatalogEntry, rows: CatalogEntry[], searching: boolean = false) {
    Column() {
      Button({ type: ButtonType.Normal }) {
        Row({ space: 8 }) {
          Text(this.groupNumber(entry)).fontWeight(FontWeight.Medium).fontSize(13).fontColor(this.color().accent)
            .width(22).height(22).textAlign(TextAlign.Center).borderRadius(11)
            .border({ width: 1, color: this.color().accent }).accessibilityLevel('no');
          Column({ space: 5 }) {
            Text(this.text(entry.title) + '（' + String(rows.length) + '）').fontSize(16)
              .fontWeight(FontWeight.Bold).fontColor(this.color().text).maxLines(3).width('100%');
            Text(String(rows.length) + ' Demo · ' + this.text((searching || this.expanded.includes(entry.id))
              ? '已展开' : '点击展开')).fontSize(12).fontColor(this.color().muted).width('100%');
          }.layoutWeight(1).alignItems(HorizontalAlign.Start);
          Text(searching || this.expanded.includes(entry.id) ? '⌄' : '›')
            .fontSize(21).fontColor(this.color().muted).opacity(0.75).accessibilityLevel('no');
        }.width('100%').alignItems(VerticalAlign.Center);
      }.width('100%').constraintSize({ minHeight: 63 }).padding({ left: 15, right: 17, top: 10, bottom: 10 })
        .backgroundColor(this.color().surface).accessibilityText(this.text(entry.title))
        .id('jobs.group.' + entry.id).onClick(() => {
          if (!searching) this.toggleGroup(entry.id);
        }).bindContextMenu(this.pinGroupMenu(entry.id), ResponseType.LongPress);
      if (searching || this.expanded.includes(entry.id)) {
        Column() {
          ForEach(rows, (child: CatalogEntry) => this.entryRow(child, true), (child: CatalogEntry) => child.id);
        }.width('100%').padding({ top: 8, bottom: 9 });
      }
    }.width('100%').backgroundColor(this.color().surface).borderRadius(14).clip(true);
  }

  @Builder
  private homePage() {
    List({ space: 16, scroller: this.homeScroller }) {
      if (this.pinnedDemos.length > 0) {
        ListItem() { this.group({ id: pinnedGroupId, title: '置顶' }, this.pinnedEntries()); }
      }
      ForEach(this.visibleGroups(), (entry: CatalogEntry) => {
        ListItem() { this.group(entry, this.groupRows(entry)); }
      }, (entry: CatalogEntry) => entry.id);
    }.width('100%').layoutWeight(1).padding({ left: 25, right: 25, top: 8, bottom: 15 })
      .id('jobs.root.list').onAppear(() => {
        if (this.pendingHomeRestore) {
          setTimeout(() => {
            if (this.mode() !== home || this.activeTab !== home) return;
            this.homeScroller.scrollTo({ xOffset: 0, yOffset: this.homeOffset });
            this.pendingHomeRestore = false;
          }, 40);
        }
      });
  }

  @Builder
  private searchPage() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        TextInput({ text: this.query, placeholder: this.text('输入关键词搜索 Demo') })
          .height(44).layoutWeight(1).backgroundColor(this.color().surface).fontColor(this.color().text)
          .placeholderColor(this.color().muted).enterKeyType(EnterKeyType.Search).id('jobs.search.input')
          .border({ width: 1, color: this.color().border }).defaultFocus(true)
          .onChange(value => { this.query = value; }).onSubmit(() => this.rememberSearch());
        Button(this.text('取消'), { type: ButtonType.Normal })
          .height(44).padding({ left: 5, right: 5 }).fontSize(16).fontColor(this.color().text)
          .backgroundColor(Color.Transparent).id('jobs.search.cancel').onClick(() => this.goBack());
      }.width('100%').padding({ left: 16, right: 16, top: 10 });
      List({ space: 12, scroller: this.searchScroller }) {
        if (this.query.trim()) {
          ForEach(this.visibleGroups(this.query), (entry: CatalogEntry) => {
            ListItem() { this.group(entry, entry.children ?? [], true); }
          }, (entry: CatalogEntry) => entry.id + ':' + this.query);
          if (!this.visibleGroups(this.query).length) {
            ListItem() {
              Text(this.text('没有匹配的 Demo')).width('100%').textAlign(TextAlign.Center)
                .padding(24).fontColor(this.color().muted);
            }
          }
        } else {
          ListItem() {
            Row() {
              Text(this.text('搜索历史')).fontColor(this.color().text).fontWeight(FontWeight.Bold).layoutWeight(1);
              if (this.history.length > 0) {
                Button(this.text('清空'), { type: ButtonType.Normal }).height(44).backgroundColor(Color.Transparent)
                  .fontColor(this.color().accent).onClick(() => this.confirmHistoryClear());
              }
            }.width('100%');
          }
          if (!this.history.length) {
            ListItem() {
              Text(this.text('输入关键词，查找 Demo。')).width('100%').textAlign(TextAlign.Center)
                .padding(24).fontColor(this.color().muted);
            }
          }
          ForEach(this.history, (term: string) => {
            ListItem() {
              SettingsRow({
                label: term,
                accessory: '›', palette: this.color(),
                onSelect: () => { this.query = term; }
              });
            }
          }, (term: string) => term);
        }
      }.width('100%').layoutWeight(1).padding({ left: 20, right: 20 });
    }.width('100%').layoutWeight(1).padding({ bottom: 12 });
  }

  private currentLanguageLabel(): string {
    return languageOptions.find(option => option.id === this.language())?.name ?? this.languageLabel();
  }

  private toggleSection(id: string): void {
    this.settingsSections = this.settingsSections.includes(id)
      ? this.settingsSections.filter(item => item !== id) : [...this.settingsSections, id];
  }

  private toggleReturnEdge(): void {
    this.homeAtEnd = !this.homeAtEnd;
    this.homeScroller.scrollEdge(this.homeAtEnd ? Edge.Bottom : Edge.Top);
  }

  private setClockVisible(visible: boolean): void {
    this.showClock = visible;
    this.preferences?.save('clock', visible);
  }

  private handleClockTouch(event: TouchEvent): void {
    event.stopPropagation();
    const finger = event.changedTouches[0];
    let now = -1;
    try {
      now = systemDateTime.getUptime(systemDateTime.TimeType.ACTIVE);
    } catch {
      // 缺失计时依据时按取消处理，不能误关时钟。
    }
    if (event.type === TouchType.Cancel || event.touches.length > 1 || !finger || now < 0) {
      if (this.clockDragging) {
        this.clockX = this.clockStartX;
        this.clockY = this.clockStartY;
      }
      this.clockFinger = -1;
      this.clockMoved = true;
      this.clockDragging = false;
      return;
    }
    if (event.type === TouchType.Down) {
      this.clockFinger = finger.id;
      this.clockDownTime = now;
      this.clockDownX = finger.windowX;
      this.clockDownY = finger.windowY;
      this.clockStartX = this.clockX;
      this.clockStartY = this.clockY;
      this.clockMoved = false;
      this.clockDragging = false;
      return;
    }
    if (finger.id !== this.clockFinger) return;
    const dx = finger.windowX - this.clockDownX;
    const dy = finger.windowY - this.clockDownY;
    // 首次越界后只认拖动，回到起点也不触发关闭。
    const held = now - this.clockDownTime >= 450;
    if (!this.clockMoved && Math.hypot(dx, dy) > 6) {
      this.clockMoved = true;
      this.clockDragging = held;
    }
    if (this.clockDragging) {
      this.clockX = Math.max(56, Math.min(this.screenWidth - 56, this.clockStartX + dx));
      this.clockY = Math.max(32, Math.min(this.screenHeight - 32, this.clockStartY + dy));
    }
    if (event.type !== TouchType.Up) return;
    this.clockFinger = -1;
    if (this.clockDragging) {
      this.clockX = this.clockX < this.screenWidth / 2 ? 56 : this.screenWidth - 56;
      this.clockDragging = false;
    } else if (!this.clockMoved && held) {
      this.setClockVisible(false);
    }
  }

  @Builder
  private separator() {
    Divider().strokeWidth(0.5).color(this.color().border).opacity(0.5).margin({ left: 19, right: 6 });
  }

  @Builder
  private settingSwitch(label: string, value: boolean, action: (value: boolean) => void) {
    Row() {
      Text(this.text(label)).fontSize(15).fontWeight(FontWeight.Medium).fontColor(this.color().text).layoutWeight(1);
      Toggle({ type: ToggleType.Switch, isOn: value }).selectedColor('#34C759').onChange(action)
        .accessibilityText(this.text(label));
    }.width('100%').constraintSize({ minHeight: 51 }).padding({ left: 19, right: 19 })
      .backgroundColor(this.color().raised);
  }

  @Builder
  private settingsPage() {
    Scroll() {
      Column({ space: 17 }) {
        Column() {
          SettingsRow({
            label: this.text(this.showSplash ? '下次开屏：开' : '下次开屏：关'),
            accessory: '›', palette: this.color(),
            onSelect: () => {
              this.showSplash = !this.showSplash;
              this.preferences?.save('splash', this.showSplash);
            }
          });
          this.separator();
          SettingsRow({
            label: this.text(this.returnToTop ? '返回：回顶部并刷新' : '返回：保持原样'),
            accessory: '›', palette: this.color(),
            onSelect: () => {
              this.returnToTop = !this.returnToTop;
              this.preferences?.save('top', this.returnToTop);
            }
          });
          this.separator();
          SettingsRow({
            label: this.text(this.showClock ? '悬浮时间：开' : '悬浮时间：关'),
            accessory: '›', palette: this.color(),
            onSelect: () => this.setClockVisible(!this.showClock)
          });
          this.separator();
          SettingsRow({
            label: this.formatted('主题切换：%@', this.themeLabel(this.theme)),
            accessory: '', palette: this.color(),
            onSelect: () => this.setTheme(nextTheme(this.theme))
          });
          this.separator();
          SettingsRow({
            label: this.text(this.drawerFollowsContent ? '侧滑菜单：内容跟随' : '侧滑菜单：内容固定'),
            accessory: '›', palette: this.color(),
            onSelect: () => {
              this.drawerFollowsContent = !this.drawerFollowsContent;
              this.preferences?.save('drawerFollowsContent', this.drawerFollowsContent);
            }
          });
          this.separator();
          SettingsRow({
            label: this.text(this.tabBarEntry ? '启动入口：TabBar' : '启动入口：Demo 列表'),
            accessory: '›', palette: this.color(),
            onSelect: () => {
              this.tabBarEntry = !this.tabBarEntry;
              this.preferences?.save('tabBarEntry', this.tabBarEntry);
            }
          });
          this.separator();
          SettingsRow({
            label: this.text(this.releaseTips ? '销毁提示：开' : '销毁提示：关'),
            accessory: '›', palette: this.color(),
            onSelect: () => {
              this.releaseTips = !this.releaseTips;
              this.preferences?.save('releaseTips', this.releaseTips);
            }
          });
          this.separator();
          this.settingSwitch('返回首页时收缩分组', this.collapseOnReturn, value => {
            this.collapseOnReturn = value;
            this.preferences?.save('collapse', value);
          });
        }.width('100%').borderRadius(24).clip(true).backgroundColor(this.color().raised);

        Column() {
          SettingsRow({
            label: this.formatted('开屏内容：%@', this.text('本地图片')),
            accessory: this.text(this.settingsSections.includes('splash') ? '收起' : '展开'), palette: this.color(),
            onSelect: () => this.toggleSection('splash')
          });
          if (this.settingsSections.includes('splash')) {
            this.separator();
            SettingsRow({
              label: this.text('本地图片'),
              accessory: '✓', palette: this.color(),
              onSelect: () => this.toggleSection('splash')
            });
          }
        }.width('100%').borderRadius(24).clip(true).backgroundColor(this.color().raised);

        Column() {
          SettingsRow({
            label: this.formatted('应用语言：%@', this.currentLanguageLabel()),
            accessory: this.text(this.settingsSections.includes('language') ? '收起' : '展开'), palette: this.color(),
            onSelect: () => this.toggleSection('language')
          });
          if (this.settingsSections.includes('language')) {
            ForEach(languageOptions, (option: LanguageOption) => {
              this.separator();
              SettingsRow({
                label: option.flag + ' ' + (option.id === 'system' ? this.text(option.name) : option.name),
                accessory: option.id === this.locale ? '✓' : '', palette: this.color(),
                onSelect: () => {
                    this.setLanguage(option.id);
                    this.toggleSection('language');
                  }
              });
            }, (option: LanguageOption) => option.id);
          }
        }.width('100%').borderRadius(24).clip(true).backgroundColor(this.color().raised);

        Column() {
          SettingsRow({
            label: this.formatted('列表主/副标题：%@', this.text(this.textStrategy)),
            accessory: this.text(this.settingsSections.includes('text') ? '收起' : '展开'), palette: this.color(),
            onSelect: () => this.toggleSection('text')
          });
          if (this.settingsSections.includes('text')) {
            ForEach(textStrategies, (strategy: string) => {
              this.separator();
              SettingsRow({
                label: this.text(strategy),
                accessory: strategy === this.textStrategy ? '✓' : '', palette: this.color(),
                onSelect: () => {
                  this.textStrategy = strategy;
                  this.preferences?.save('textStrategy', strategy);
                  this.toggleSection('text');
                }
              });
            }, (strategy: string) => strategy);
          }
        }.width('100%').borderRadius(24).clip(true).backgroundColor(this.color().raised);
      }.width('100%').alignItems(HorizontalAlign.Start).padding({ left: 16, right: 16, top: 17, bottom: 18 });
    }.width('100%').layoutWeight(1).align(Alignment.Top).backgroundColor(this.color().surface);
  }

  @Builder
  private worldClockPage() {
    Column() {
      this.settingSwitch(this.clock12Hour ? '12小时制' : '24小时制', this.clock12Hour, value => {
        this.clock12Hour = value;
        this.preferences?.save('clock12Hour', value);
        this.updateClock();
      });
      Scroll() {
        Column({ space: 8 }) {
          Column({ space: 6 }) {
            Text(this.text('当前时区')).fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.color().text);
            Text(this.clock).fontSize(36).fontWeight(FontWeight.Bold).fontColor(this.color().text);
            Text(new Date().toLocaleDateString()).fontSize(15).fontColor(this.color().muted);
          }.alignItems(HorizontalAlign.Start).width('100%').padding(20)
            .borderRadius(16).backgroundColor(this.color().surface);
          Text(this.text('世界时区')).fontSize(14).fontColor(this.color().muted).padding({ top: 8 });
          ForEach(worldTimeZones, (zone: WorldTimeZone) => {
            Row({ space: 8 }) {
              Column({ space: 4 }) {
                Text(this.text(zone.name)).fontSize(17).fontColor(this.color().text);
                Text(zone.abbreviation).fontSize(12).fontColor(this.color().muted);
              }.layoutWeight(1).alignItems(HorizontalAlign.Start);
              Text(this.clockValue(zone.zone)).fontSize(21).fontColor(this.color().text);
            }.width('100%').padding({ top: 12, bottom: 12 });
            this.separator();
          }, (zone: WorldTimeZone) => zone.zone);
        }.width('100%').alignItems(HorizontalAlign.Start).padding(16);
      }.width('100%').layoutWeight(1);
    }.width('100%').layoutWeight(1).id('jobs.worldClock');
  }

  @Builder
  private recentPage() {
    List({ space: 8 }) {
      if (!this.recent.length) {
        ListItem() {
          Text(this.text('暂无数据')).width('100%').textAlign(TextAlign.Center).padding(22).fontColor(this.color().muted);
        }
      }
      ForEach(this.recent, (id: string) => {
        if (this.store?.find(id)) {
          ListItem() { this.entryRow(this.store?.find(id) as CatalogEntry); }
        }
      }, (id: string) => id);
    }.width('100%').layoutWeight(1).padding(16).id('jobs.recent');
  }

  @Builder
  private userInfoPage() {
    Column({ space: 10 }) {
      Text('HarmonyOS').width('100%').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.color().text);
      Text(deviceInfo.manufacture + ' · ' + deviceInfo.productModel).width('100%').fontColor(this.color().text);
      Text(deviceInfo.osFullName).width('100%').fontColor(this.color().muted);
      SettingsRow({
        label: this.text('复制设备信息'),
        accessory: '›', palette: this.color(),
        onSelect: () => this.copyDevice()
      });
      if (this.status) Text(this.status).width('100%').fontSize(13).fontColor(this.color().muted);
    }.width('100%').layoutWeight(1).padding(16).id('jobs.userInfo');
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
        } else if (id === 'JobsRemoteKitsDemo') {
          JobsRemoteKitsLab();
        } else if (id === 'JobsMobileDBDemo') {
          MobileDatabaseLab({ palette: this.color(), localize: (label: string) => this.text(label) });
        } else if (id === 'JobsMediaGridDemo' || id === 'JobsMomentsGridDemo') {
          GridLab({ palette: this.color(), moments: id === 'JobsMomentsGridDemo' });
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
  private drawerRows() {
    SettingsRow({
      label: '♙    ' + this.text('用户信息'),
      accessory: '›', palette: this.color(),
      onSelect: () => this.goto(userInfo)
    });
    SettingsRow({
      label: '⚠    ' + this.text('崩溃日志'),
      accessory: '›', palette: this.color(),
      onSelect: () => this.goto(crashLog)
    });
    SettingsRow({
      label: '◷    ' + this.text('最近使用'),
      accessory: '›', palette: this.color(),
      onSelect: () => this.goto(recentDemos)
    });
    SettingsRow({
      label: '⚙    ' + this.text('设置'),
      accessory: '›', palette: this.color(),
      onSelect: () => this.goto(settings)
    });
    SettingsRow({
      label: 'ⓘ    ' + this.text('关于'),
      accessory: '›', palette: this.color(),
      onSelect: () => {
        this.toggleDrawer(false);
        this.toast(this.text('关于'));
      }
    });
  }

  @Builder
  private drawerPanel() {
    Stack({ alignContent: Alignment.Start }) {
      Row().width('100%').height('100%').backgroundColor(this.color().overlay)
        .onClick(() => this.toggleDrawer(false));
      Scroll() {
        Column() {
          Image($rawfile('jobs_logo.png')).width(52).height(52).borderRadius(12).alt('Jobs')
            .margin({ top: 68, bottom: 8 });
          Text(this.startDate).fontSize(12).fontColor(this.color().muted)
            .textAlign(TextAlign.Center).width('100%').padding({ left: 8, right: 8 })
            .margin({ bottom: 21 }).id('jobs.drawer.installationDate');
          this.drawerRows();
        }.width('100%');
      }.height('100%').width('50%').align(Alignment.Top).backgroundColor(this.color().raised).id('jobs.drawer')
        .transition(TransitionEffect.translate({ x: '-100%' }))
        .parallelGesture(PanGesture({ direction: PanDirection.Horizontal, distance: 24 }).onActionEnd(event => {
          if (event.offsetX < -28) this.toggleDrawer(false);
        }));
    }.width('100%').height('100%');
  }

  @Builder
  private functionMenu() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Row().width('100%').height('100%').onClick(() => { this.menu = ''; });
      Column() {
        SettingsRow({
          label: this.text('搜索'),
          accessory: '', palette: this.color(),
          onSelect: () => this.goto(search)
        });
        this.separator();
        SettingsRow({
          label: this.text(this.expanded.length ? '全部收缩' : '全部展开'),
          accessory: '', palette: this.color(),
          onSelect: () => this.toggleAllGroups()
        });
        this.separator();
        SettingsRow({
          label: this.text('设置'),
          accessory: '', palette: this.color(),
          onSelect: () => this.goto(settings)
        });
      }.width(171).borderRadius(14).clip(true).shadow({ radius: 14, color: '#26000000', offsetY: 4 })
        .border({ width: 1, color: this.color().border }).margin({ right: 14, top: 49 })
        .backgroundColor(this.color().raised).id('jobs.root.functionMenu');
    }.width('100%').height('100%');
  }

  @Builder
  private floatingControls() {
    if (this.showClock) {
      Button({ type: ButtonType.Normal }) {
        Column({ space: 2 }) {
          Text(this.text('当前时间')).fontSize(15).fontColor(Color.White).maxLines(1);
          Text(this.clock).fontSize(16).fontWeight(FontWeight.Bold).fontColor(Color.White).maxLines(1);
        }.width('100%');
      }.width(112).height(62).padding({ left: 5, right: 5 }).backgroundColor('#1565C0').borderRadius(10)
        .position({ x: this.clockX - 56 + this.drawerContentOffset(), y: this.clockY - 31 }).id('jobs.root.time')
        .accessibilityText(this.text('世界时钟'))
        .onTouch(event => this.handleClockTouch(event))
        .onClick(() => {
          if (this.showClock && !this.clockMoved) this.goto(worldClock);
        });
    }
    Button(this.text('按'), { type: ButtonType.Normal }).width(49).height(49).padding(0)
      .fontColor(Color.White).fontSize(15).backgroundColor('#C52BCF').borderRadius(25)
      .border({ width: this.fusePressed ? 3 : 0, color: Color.White, radius: 25 })
      .position({ x: 15 + this.drawerContentOffset(), y: this.screenHeight - (this.tabBarEntry ? 100 : 78) })
      .id('jobs.root.fuse')
      .accessibilityText(this.text('切换列表顶部与底部')).onClick(() => this.toggleReturnEdge())
      .gesture(LongPressGesture({ duration: 800 }).onAction(() => { this.fusePressed = true; })
        .onActionEnd(() => { this.fusePressed = false; }).onActionCancel(() => { this.fusePressed = false; }));
    Button(String(this.spinCount), { type: ButtonType.Normal }).width(49).height(49).padding(0)
      .fontColor(Color.White).fontSize(19).backgroundColor('#FF8B22').borderRadius(25)
      .rotate({ angle: (this.spinCount % 18) * 20 })
      .position({ x: this.screenWidth - 61 + this.drawerContentOffset(),
        y: this.screenHeight - (this.tabBarEntry ? 100 : 78) })
      .id('jobs.root.spin').accessibilityText(this.text(this.spinPlaying ? '暂停旋转计时' : '继续旋转计时'))
      .onClick(() => { this.spinPlaying = !this.spinPlaying; })
      .gesture(LongPressGesture({ duration: 800 }).onAction(() => this.toast(this.text('长按了悬浮按钮'))));
  }

  private drawerContentOffset(): number {
    return this.drawer && this.drawerFollowsContent ? this.screenWidth / 2 : 0;
  }

  @Builder
  private tab(title: string, icon: string, id: string) {
    Button({ type: ButtonType.Normal }) {
      Column({ space: 3 }) {
        Text(icon).fontSize(18).fontColor(this.activeTab === id ? this.color().accent : this.color().muted);
        Text(this.text(title)).fontSize(11).fontColor(this.activeTab === id ? this.color().accent : this.color().muted);
      }.width('100%');
    }.layoutWeight(1).height(52).padding(0).backgroundColor(this.color().raised)
      .accessibilityText(this.text(title)).onClick(() => {
        if (this.activeTab === home) this.homeOffset = this.homeScroller.currentOffset().yOffset;
        this.activeTab = id;
        this.pendingHomeRestore = id === home;
      });
  }

  @Builder
  private tabBar() {
    Row() {
      this.tab('Demo', '☷', home);
      this.tab('消息', '✉', messageDemoId);
      this.tab('我的', '♙', userInfo);
    }.width('100%').backgroundColor(this.color().raised).id('jobs.root.tabs');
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
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        if (this.mode() !== search) this.header();
        if (this.mode() === home && this.activeTab === home) this.homePage();
        else if (this.mode() === search) this.searchPage();
        else if (this.mode() === settings) this.settingsPage();
        else if (this.mode() === worldClock) this.worldClockPage();
        else if (this.mode() === recentDemos) this.recentPage();
        else if (this.mode() === userInfo) this.userInfoPage();
        else if (this.mode() === crashLog) {
          Text(this.text('暂无崩溃日志')).layoutWeight(1).width('100%').textAlign(TextAlign.Center)
            .fontColor(this.color().muted).id('jobs.crashLog.empty');
        } else if (this.mode() === ordinaryMessages) {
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
        } else if (this.mode() === home && this.activeTab === messageDemoId) {
          Column() {
            MessageLab({
              palette: this.color(), localize: (label: string) => this.text(label),
              openOrdinary: () => this.goto(ordinaryMessages)
            });
          }.width('100%').layoutWeight(1);
        } else if (this.mode() === home && this.activeTab === userInfo) {
          Column() { this.drawerRows(); }.width('100%').layoutWeight(1);
        } else this.detailPage();
        if (this.mode() === home && this.tabBarEntry) this.tabBar();
      }.width('100%').height('100%').backgroundColor(this.color().background)
        .translate({ x: this.drawerContentOffset() });
      if (this.mode() === home && this.activeTab === home) this.floatingControls();
      if (this.mode() === home && this.menu === 'function') this.functionMenu();
      if (this.drawer) this.drawerPanel();
      if (this.splash) this.splashPage();
    }.width('100%').height('100%').backgroundColor(this.color().background).clip(true)
      .onAreaChange((_previous: Area, current: Area) => {
        this.screenWidth = Number(current.width);
        this.screenHeight = Number(current.height);
        this.clockX = Math.min(this.screenWidth - 56, this.clockX);
        this.clockY = Math.min(this.screenHeight - 32, this.clockY);
      })
      .parallelGesture(PanGesture({ direction: PanDirection.Horizontal, distance: 24 }).onActionEnd(event => {
        if (this.mode() !== home || this.activeTab !== home || this.drawer || this.menu || this.splash) return;
        const finger = event.fingerList[0];
        if (finger && finger.localX - event.offsetX <= 24 && event.offsetX > 45) this.toggleDrawer(true);
      }));
  }
}
