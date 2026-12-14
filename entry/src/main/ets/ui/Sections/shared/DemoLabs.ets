import { pasteboard } from '@kit.BasicServicesKit';
import { DemoPreferences, Palette, StoredRecord, implementedKind, paletteFor, remainingSeconds } from 'jobs_demo';
import { MicroAppLab } from '../micro-apps/MicroAppLab';
import { DemoAction } from '../../DemoAction';

interface CheckedPerson {
  name?: string;
  age?: number | string;
}

@Component
export struct DemoLabs {
  @Prop demoId: string = '';
  @Prop palette: Palette = paletteFor('system', false);
  preferences?: DemoPreferences;
  @State private value: number = 0;
  @State private running: boolean = false;
  @State private reverse: boolean = false;
  @State private time: string = '';
  @State private laps: string[] = [];
  @State private feedback: string = '';
  @State private name: string = '';
  @State private age: string = '';
  @State private selected: string = '';
  @State private rows: StoredRecord[] = [];
  @State private input: string = '';
  @State private secret: string = '';
  @State private reveal: boolean = false;
  @State private history: string[] = [];
  @State private choices: boolean = false;
  @State private angle: number = -90;
  @State private emphasis: boolean = false;
  @State private output: string = '';
  @State private decode: boolean = false;
  private timer: number = -1;
  private origin: number = 0;
  private elapsed: number = 0;
  private deadline: number = 0;
  private remainingMs: number = 7000;

  aboutToAppear(): void {
    this.rows = this.preferences?.records(this.demoId) ?? [];
    this.history = this.preferences?.list('native.search.history') ?? [];
    if (this.kind() === 'draft') this.input = this.preferences?.string('draft.text') ?? '';
    if (this.demoId === 'ClockDemoVC') this.updateClock();
    if (this.isCountdown()) this.value = 7;
  }

  aboutToDisappear(): void {
    clearInterval(this.timer);
  }

  private kind(): string {
    return implementedKind(this.demoId);
  }

  private isCountdown(): boolean {
    return this.demoId === 'JobsCountdownDemoVC' || this.demoId === 'JobsCountdownLayerDemoVC';
  }

  private isProgress(): boolean {
    return this.demoId === 'JobsSysProgressDemoVC' || this.demoId === 'JobsProgressDemoVC' || this.demoId === 'FTDashboadDemoVC';
  }

  private updateClock(): void {
    this.time = new Date().toLocaleTimeString();
    this.running = true;
    this.timer = setInterval(() => { this.time = new Date().toLocaleTimeString(); }, 1000);
  }

  private stop(): void {
    clearInterval(this.timer);
    this.running = false;
  }

  private resetTimer(): void {
    this.stop();
    this.elapsed = 0;
    this.remainingMs = 7000;
    this.value = this.isCountdown() ? 7 : this.reverse ? 100 : 0;
    this.laps = [];
    this.feedback = '';
  }

  private actionTimer(): void {
    if (this.running) {
      if (this.isCountdown()) this.remainingMs = Math.max(0, this.deadline - Date.now());
      else if (!this.isProgress()) this.elapsed = Date.now() - this.origin + this.elapsed;
      this.stop();
      return;
    }
    this.feedback = '';
    this.running = true;
    this.origin = Date.now();
    if (this.isCountdown()) {
      this.remainingMs = this.remainingMs || 7000;
      this.deadline = this.origin + this.remainingMs;
      this.value = remainingSeconds(this.deadline, this.origin);
    } else if (this.isProgress() && this.value === (this.reverse ? 0 : 100)) {
      this.value = this.reverse ? 100 : 0;
    }
    this.timer = setInterval(() => {
      if (this.isCountdown()) {
        this.value = remainingSeconds(this.deadline, Date.now());
        if (this.value === 0) {
          this.remainingMs = 0;
          this.stop();
          this.feedback = '计时完成';
        }
      } else if (this.isProgress()) {
        this.value = Math.max(0, Math.min(100, this.value + (this.reverse ? -2 : 2)));
        if (this.value === (this.reverse ? 0 : 100)) {
          this.stop();
          this.feedback = '进度完成';
        }
      } else {
        this.value = this.elapsed + Date.now() - this.origin;
      }
    }, 50);
  }

  private timeLabel(): string {
    if (this.demoId === 'ClockDemoVC') return this.time;
    if (this.isCountdown()) return String(this.value) + ' 秒';
    if (this.isProgress()) return String(this.value) + '%';
    return (this.value / 1000).toFixed(1) + ' 秒';
  }

  private changeRecord(edit: boolean): void {
    const age = Number(this.age);
    if (!this.name.trim() || !this.age.trim() || !Number.isInteger(age) || age < 0 || age > 150) {
      this.feedback = '请输入姓名和 0 到 150 的年龄';
      return;
    }
    if (!edit && this.rows.length >= 32) {
      this.feedback = '最多保存 32 条记录';
      return;
    }
    const row: StoredRecord = {
      id: edit ? this.selected : Date.now().toString() + '-' + Math.random().toString(36).slice(2, 7),
      name: this.name.trim(),
      age
    };
    if (this.persistRows(edit ? this.rows.map(item => item.id === this.selected ? row : item) : [...this.rows, row])) {
      this.feedback = edit ? '已修改' : '已新增';
    }
  }

  private persistRows(rows: StoredRecord[]): boolean {
    if (!this.preferences?.saveRecords(this.demoId, rows)) {
      this.feedback = '本地写入失败';
      return false;
    }
    this.rows = rows;
    return true;
  }

  private chooseRecord(row: StoredRecord): void {
    this.selected = row.id;
    this.name = row.name;
    this.age = String(row.age);
  }

  private confirmDelete(all: boolean): void {
    this.getUIContext().getPromptAction().showDialog({
      message: all ? '清空这个 Demo 的记录？' : '删除选中的记录？',
      buttons: [{ text: '取消', color: this.palette.accent }, { text: '确定', color: this.palette.danger }]
    }).then(result => {
      if (result.index === 1 && this.persistRows(all ? [] : this.rows.filter(row => row.id !== this.selected))) {
        this.selected = '';
        this.name = '';
        this.age = '';
        this.feedback = '已删除';
      }
    }).catch(() => {});
  }

  private saveQuery(): void {
    const term = this.input.trim();
    if (!term) return;
    this.history = this.preferences?.touchList('native.search.history', term, 12) ?? this.history;
    this.feedback = '已搜索 ' + term;
  }

  private showAlert(): void {
    this.getUIContext().getPromptAction().showDialog({
      title: '系统弹出框', message: '请选择确定或取消',
      buttons: [{ text: '取消', color: this.palette.muted }, { text: '确定', color: this.palette.accent }]
    }).then(result => { this.feedback = result.index === 1 ? '已确定' : '已取消'; }).catch(() => {});
  }

  private showToast(): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: '操作完成' });
    } catch {
      this.feedback = '当前无法显示提示';
    }
  }

  private copy(): void {
    try {
      pasteboard.getSystemPasteboard().setDataSync(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.input));
      this.feedback = '已复制';
    } catch {
      this.feedback = '复制失败';
    }
  }

  private readClipboard(): void {
    try {
      pasteboard.getSystemPasteboard().getData().then(data => {
        this.output = data.getPrimaryText();
      }).catch(() => { this.feedback = '无法读取剪贴板'; });
    } catch {
      this.feedback = '无法读取剪贴板';
    }
  }

  private randomize(): void {
    this.output = [9, 99, 999, 10000].map(max => String(Math.floor(Math.random() * (max + 1)))).join(' · ');
  }

  private safeDecode(): void {
    try {
      const parsed = JSON.parse(this.input) as CheckedPerson;
      const name = typeof parsed.name === 'string' && parsed.name.trim() ? parsed.name : '未知';
      const age = Number(parsed.age);
      this.output = JSON.stringify({ name, age: Number.isFinite(age) ? age : 0 });
    } catch {
      this.output = 'JSON 格式无效';
    }
  }

  private archive(): void {
    if (this.decode) {
      try {
        const parts = JSON.parse(this.input) as string[][];
        let result = '';
        parts.forEach(part => {
          const count = Number(part[1]);
          if (Array.from(part[0]).length !== 1 || !Number.isInteger(count) || count < 1 || result.length + part[0].length * count > 2000) {
            throw new Error('压缩记录无效');
          }
          result += part[0].repeat(count);
        });
        this.output = result;
      } catch {
        this.output = '压缩记录无效';
      }
      return;
    }
    const groups: string[][] = [];
    const characters = Array.from(this.input);
    let start = 0;
    while (start < characters.length) {
      let end = start + 1;
      while (end < characters.length && characters[end] === characters[start]) end += 1;
      groups.push([characters[start], String(end - start)]);
      start = end;
    }
    this.output = JSON.stringify(groups);
  }

  @Builder
  private caption(title: string) {
    Text(title).fontSize(13).fontColor(this.palette.muted).width('100%');
  }

  @Builder
  private timerDemo() {
    Text(this.timeLabel()).width('100%').textAlign(TextAlign.Center).fontSize(38)
      .fontWeight(FontWeight.Bold).fontColor(this.palette.accent).padding(25)
      .backgroundColor(this.palette.surface).borderRadius(14);
    if (this.isProgress()) {
      Progress({ value: this.value, total: 100, type: this.demoId === 'FTDashboadDemoVC' ? ProgressType.Ring : ProgressType.Linear })
        .color(this.palette.accent).backgroundColor(this.palette.surface).height(40).width('100%');
      DemoAction({
        label: this.reverse ? '切换正向' : '切换反向',
        palette: this.palette,
        onTap: () => { this.reverse = !this.reverse; this.resetTimer(); }
      });
    }
    if (this.demoId !== 'ClockDemoVC') {
      Row({ space: 8 }) {
        DemoAction({
          label: this.running ? '暂停' : '开始',
          palette: this.palette,
          primary: true,
          onTap: () => this.actionTimer()
        });
        DemoAction({
          label: '重置',
          palette: this.palette,
          onTap: () => this.resetTimer()
        });
        if (!this.isProgress() && !this.isCountdown()) {
          DemoAction({
            label: '记次',
            palette: this.palette,
            primary: false,
            active: this.running,
            onTap: () => { this.laps = [this.timeLabel(), ...this.laps].slice(0, 12); }
          });
        }
      }.width('100%');
      ForEach(this.laps, (lap: string, index: number) => {
        this.caption('第 ' + String(this.laps.length - index) + ' 次 · ' + lap);
      }, (lap: string, index: number) => lap + String(index));
    }
  }

  @Builder
  private storageDemo() {
    this.caption('记录保存在当前 Demo 的 HarmonyOS 用户首选项。');
    TextInput({ text: this.name, placeholder: '输入姓名' }).maxLength(45).fontColor(this.palette.text)
      .backgroundColor(this.palette.surface).onChange(value => { this.name = value; });
    TextInput({ text: this.age, placeholder: '输入年龄' }).type(InputType.Number).maxLength(3)
      .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => { this.age = value; });
    Flex({ wrap: FlexWrap.Wrap }) {
      DemoAction({
        label: '新增',
        palette: this.palette,
        primary: true,
        onTap: () => this.changeRecord(false)
      });
      DemoAction({
        label: '修改选中项',
        palette: this.palette,
        primary: false,
        active: !!this.selected,
        onTap: () => this.changeRecord(true)
      });
      DemoAction({
        label: '删除选中项',
        palette: this.palette,
        primary: false,
        active: !!this.selected,
        onTap: () => this.confirmDelete(false)
      });
      DemoAction({
        label: '查询全部',
        palette: this.palette,
        onTap: () => { this.rows = this.preferences?.records(this.demoId) ?? []; this.feedback = '已查询'; }
      });
      if (this.demoId === 'WCDBDemoVC') DemoAction({
        label: '清空记录',
        palette: this.palette,
        primary: false,
        active: this.rows.length > 0,
        onTap: () => this.confirmDelete(true)
      });
    }.width('100%');
    this.caption(this.rows.length === 0 ? '暂无数据' : String(this.rows.length) + ' 条记录');
    ForEach(this.rows, (row: StoredRecord) => {
      Button(row.name + ' · ' + row.age, { type: ButtonType.Normal }).width('100%').height(44)
        .fontColor(this.selected === row.id ? this.palette.accentText : this.palette.text)
        .backgroundColor(this.selected === row.id ? this.palette.accent : this.palette.surface)
        .onClick(() => this.chooseRecord(row));
    }, (row: StoredRecord) => row.id + ':' + row.name + ':' + row.age);
  }

  @Builder
  private formContent() {
    if (this.demoId === 'UITextViewDemoVC' || this.kind() === 'draft') {
      TextArea({ text: this.input, placeholder: this.kind() === 'draft' ? '分享此刻的想法' : '输入多行文本' })
        .height(140).maxLength(500).fontColor(this.palette.text).backgroundColor(this.palette.surface)
        .onChange(value => { this.input = value; });
    } else {
      TextInput({ text: this.input, placeholder: this.demoId === 'JobsSwiftSearcherDemoVC' ? '输入关键词搜索' : '输入文字' })
        .height(46).maxLength(120).fontColor(this.palette.text).backgroundColor(this.palette.surface)
        .enterKeyType(this.demoId === 'JobsSwiftSearcherDemoVC' ? EnterKeyType.Search : EnterKeyType.Done)
        .onChange(value => { this.input = value; }).onSubmit(() => { this.saveQuery(); });
      if (this.demoId === 'UITextFieldDemoVC' || this.demoId === 'KeyboardDemoVC') {
        TextInput({ text: this.secret, placeholder: '输入密码' }).height(46).maxLength(120)
          .type(this.reveal ? InputType.Normal : InputType.Password)
          .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => { this.secret = value; });
        DemoAction({
          label: this.reveal ? '隐藏密码' : '显示密码',
          palette: this.palette,
          onTap: () => { this.reveal = !this.reveal; }
        });
      }
    }
    this.caption('已输入 ' + String(this.input.length) + ' 个字符');
    if (this.kind() === 'draft') {
      Row({ space: 8 }) {
        DemoAction({
          label: '保存草稿',
          palette: this.palette,
          primary: true,
          onTap: () => { this.preferences?.save('draft.text', this.input); this.feedback = '草稿已保存'; }
        });
        DemoAction({
          label: '模拟发布',
          palette: this.palette,
          primary: false,
          active: !!this.input.trim(),
          onTap: () => {
            this.input = '';
            this.preferences?.save('draft.text', '');
            this.feedback = '已在本机完成演示发布';
          }
        });
      }
    } else if (this.demoId === 'JobsSwiftSearcherDemoVC') {
      Row({ space: 8 }) {
        DemoAction({
          label: '搜索',
          palette: this.palette,
          primary: true,
          active: !!this.input.trim(),
          onTap: () => this.saveQuery()
        });
        DemoAction({
          label: '清空历史',
          palette: this.palette,
          onTap: () => { this.history = []; this.preferences?.saveList('native.search.history', []); }
        });
      }
      ForEach(this.history, (term: string) => {
        DemoAction({
          label: term,
          palette: this.palette,
          onTap: () => { this.input = term; this.saveQuery(); }
        });
      }, (term: string) => term);
    } else {
      Row({ space: 8 }) {
        DemoAction({
          label: '清空',
          palette: this.palette,
          onTap: () => { this.input = ''; this.secret = ''; }
        });
        DemoAction({
          label: '收起键盘',
          palette: this.palette,
          onTap: () => this.getUIContext().getFocusController().clearFocus()
        });
      }
    }
  }

  @Builder
  private buttonDemo() {
    if (this.demoId === 'UIAlertDemoVC') DemoAction({
      label: '打开对话框',
      palette: this.palette,
      primary: true,
      onTap: () => this.showAlert()
    });
    else if (this.demoId === 'ToastDemoVC') DemoAction({
      label: '显示提示',
      palette: this.palette,
      primary: true,
      onTap: () => this.showToast()
    });
    else if (this.demoId === 'JobsContextMenuDemoVC' || this.demoId === 'FSPopoverDemoVC') {
      DemoAction({
        label: this.choices ? '收起选项' : '打开选项',
        palette: this.palette,
        primary: true,
        onTap: () => { this.choices = !this.choices; }
      });
      if (this.choices) {
        ForEach(['选项一', '选项二', '选项三'], (item: string) => {
          DemoAction({
            label: item,
            palette: this.palette,
            onTap: () => { this.feedback = '已选择 ' + item; this.choices = false; }
          });
        }, (item: string) => item);
      }
    } else {
      Text(String(this.value)).fontSize(40).fontWeight(FontWeight.Bold).fontColor(this.palette.accent)
        .textAlign(TextAlign.Center).width('100%').padding(22).backgroundColor(this.palette.surface).borderRadius(12);
      Row({ space: 8 }) {
        DemoAction({
          label: '－',
          palette: this.palette,
          primary: false,
          active: this.value > 0,
          onTap: () => { this.value -= 1; this.feedback = '已减少'; }
        });
        DemoAction({
          label: '＋',
          palette: this.palette,
          primary: true,
          onTap: () => { this.value += 1; this.feedback = '已点按 ' + String(this.value) + ' 次'; }
        });
        DemoAction({
          label: '重置',
          palette: this.palette,
          onTap: () => { this.value = 0; this.feedback = '已重置'; }
        });
      }
      if (this.demoId === 'JobsControlEventsDemoVC') {
        Button('长按响应').backgroundColor(this.palette.surface).fontColor(this.palette.accent)
          .gesture(LongPressGesture().onAction(() => { this.feedback = '已长按'; }));
      }
    }
  }

  @Builder
  private textDemo() {
    if (this.demoId === 'JobsLabelRotationDemoVC') {
      TextInput({ text: this.input, placeholder: '输入的内容' }).maxLength(24).fontColor(this.palette.text)
        .backgroundColor(this.palette.surface).onChange(value => { this.input = value; });
      Flex({ wrap: FlexWrap.Wrap }) {
        DemoAction({
          label: '朝左',
          palette: this.palette,
          primary: this.angle === -90,
          onTap: () => { this.angle = -90; }
        });
        DemoAction({
          label: '朝上',
          palette: this.palette,
          primary: this.angle === 0,
          onTap: () => { this.angle = 0; }
        });
        DemoAction({
          label: '朝右',
          palette: this.palette,
          primary: this.angle === 90,
          onTap: () => { this.angle = 90; }
        });
        DemoAction({
          label: '朝下',
          palette: this.palette,
          primary: this.angle === 180,
          onTap: () => { this.angle = 180; }
        });
      }.width('100%');
      Column() {
        Text(this.input || '输入的内容').fontSize(19).fontWeight(FontWeight.Bold).fontColor(this.palette.accent)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).rotate({ angle: this.angle }).animation({ duration: 230 });
      }.width('100%').height(228).justifyContent(FlexAlign.Center).backgroundColor(this.palette.surface).borderRadius(12);
    } else if (this.demoId === 'JobsBulletTextDemoVC') {
      this.caption('•　第一行文字及左侧项目符号');
      this.caption('•　第二行示例。内容换行后，仍在同一文本段落内。');
    } else if (this.demoId === 'RichTextDemoVC') {
      Text() {
        Span('合理').fontColor(this.palette.accent).fontWeight(FontWeight.Bold);
        Span('布局 · ').fontColor(this.palette.text);
        Span('富文本').fontColor(this.palette.danger).decoration({ type: TextDecorationType.Underline });
      }.width('100%').fontSize(21).padding(20).backgroundColor(this.palette.surface).borderRadius(12);
    } else {
      Text('轻点或长按此标签').width('100%').padding(20).fontSize(18).borderRadius(12)
        .backgroundColor(this.emphasis ? this.palette.accent : this.palette.surface)
        .fontColor(this.emphasis ? this.palette.accentText : this.palette.text)
        .onClick(() => { this.feedback = '已轻点'; })
        .gesture(LongPressGesture().onAction(() => { this.emphasis = !this.emphasis; this.feedback = '已长按'; }));
    }
  }

  @Builder
  private utilityDemo() {
    if (this.demoId === 'JobsRandomNumberDemoVC') {
      DemoAction({
        label: '生成随机数',
        palette: this.palette,
        primary: true,
        onTap: () => this.randomize()
      });
    } else {
      TextArea({ text: this.input, placeholder: '输入内容' }).height(116).maxLength(2000)
        .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => { this.input = value; });
      if (this.demoId === 'JobsClipboardCueDemoVC') {
        Row({ space: 8 }) {
          DemoAction({
            label: '复制',
            palette: this.palette,
            primary: true,
            active: !!this.input,
            onTap: () => this.copy()
          });
          PasteButton().padding(10).onClick((_event, result) => {
            if (result === PasteButtonOnClickResult.SUCCESS) this.readClipboard();
            else this.feedback = '未获剪贴板临时读取授权';
          });
        }
      } else if (this.demoId === 'SafeCodableDemoVC') {
        Row({ space: 8 }) {
          DemoAction({
            label: '解码 JSON',
            palette: this.palette,
            primary: true,
            active: !!this.input,
            onTap: () => this.safeDecode()
          });
          DemoAction({
            label: '填入示例',
            palette: this.palette,
            onTap: () => { this.input = '{"name":null,"age":"24"}'; }
          });
        }
      } else {
        this.caption('游程编码示例。重复字符以字符和次数表示。');
        Row({ space: 8 }) {
          DemoAction({
            label: this.decode ? '切换为压缩' : '切换为解压',
            palette: this.palette,
            onTap: () => { this.decode = !this.decode; }
          });
          DemoAction({
            label: this.decode ? '解压' : '压缩',
            palette: this.palette,
            primary: true,
            onTap: () => this.archive()
          });
        }
      }
    }
    if (this.output) {
      Text(this.output).width('100%').fontColor(this.palette.text).padding(12).copyOption(CopyOptions.LocalDevice)
        .backgroundColor(this.palette.surface).borderRadius(9);
    }
  }

  build() {
    if (this.kind() === 'microapp') {
      MicroAppLab({ palette: this.palette, preferences: this.preferences });
    } else {
      Scroll() {
        Column({ space: 12 }) {
          if (this.kind() === 'timer') this.timerDemo();
          else if (this.kind() === 'storage') this.storageDemo();
          else if (this.kind() === 'input' || this.kind() === 'draft') this.formContent();
          else if (this.kind() === 'button') this.buttonDemo();
          else if (this.kind() === 'text') this.textDemo();
          else if (this.kind() === 'utility') this.utilityDemo();
          else {
            Text('此 Demo 待移植').width('100%').textAlign(TextAlign.Center).fontSize(18)
              .fontColor(this.palette.text).padding({ top: 58 });
            Text(this.demoId).width('100%').textAlign(TextAlign.Center).fontSize(12).fontColor(this.palette.muted);
          }
          if (this.feedback) this.caption(this.feedback);
        }.width('100%').alignItems(HorizontalAlign.Start).padding(16);
      }.width('100%').layoutWeight(1);
    }
  }
}
