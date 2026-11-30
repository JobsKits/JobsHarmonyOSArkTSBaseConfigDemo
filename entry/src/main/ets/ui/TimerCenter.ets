import { Palette, TimerTask, createTimerTask, paletteFor, setTaskState, tickTask } from 'jobs_demo';

@Component
export struct TimerCenter {
  @Prop demoId: string = '';
  @Prop palette: Palette = paletteFor('system', false);
  @State private tasks: TimerTask[] = [];
  @State private logs: string[] = [];
  @State private words: string = '';
  @State private emitted: string = '';
  @State private taps: number = 0;
  @State private dispatched: number = 0;
  private throttleUntil: number = 0;
  private scheduler: number = -1;
  private debounce: number = -1;

  aboutToAppear(): void {
    if (this.isWorker()) return;
    if (this.demoId === 'JobsMultiTimerTableDemoVC') {
      this.tasks = [
        createTimerTask('row1', '计时一', 5000, false),
        createTimerTask('row2', '计时二', 8000, false),
        createTimerTask('row3', '计时三', 12000, false)
      ];
    } else {
      this.tasks = [
        createTimerTask('taskA', 'A 持续任务', 1000, true),
        createTimerTask('taskB', 'B 持续任务', 1800, true),
        createTimerTask('oneShot', '一次性任务', 3000, false)
      ];
    }
    this.scheduler = setInterval(() => this.advance(), 100);
  }

  aboutToDisappear(): void {
    clearInterval(this.scheduler);
    clearTimeout(this.debounce);
  }

  private isWorker(): boolean {
    return this.demoId === 'JobsWorkerDemoVC';
  }

  private advance(): void {
    if (!this.tasks.some(task => task.state === 'active')) return;
    const now = Date.now();
    this.tasks = this.tasks.map(task => {
      const next = tickTask(task, now);
      if (next.count > task.count && task.repeats) this.note(task.name + ' · 第 ' + next.count + ' 次');
      if (next.state === 'done' && task.state === 'active') this.note(task.name + ' · 已触发并结束');
      return next;
    });
  }

  private update(action: string, id: string = ''): void {
    const now = Date.now();
    this.tasks = this.tasks.map(task => id && id !== task.id ? task : setTaskState(task, action, now));
  }

  private rowTask(id: string): TimerTask {
    return this.tasks.find(task => task.id === id) ?? createTimerTask(id, '', 1000, false);
  }

  private rowText(id: string): string {
    const task = this.rowTask(id);
    if (task.state === 'done') return '已完成';
    if (task.state === 'idle') return '未开始';
    const prefix = task.state === 'paused' ? '已暂停 · ' : '运行中 · ';
    const countdown = (task.remaining / 1000).toFixed(1) + ' 秒';
    return prefix + countdown + (task.repeats ? ' · ' + task.count + ' 次' : '');
  }

  private note(message: string): void {
    this.logs = [new Date().toLocaleTimeString() + ' · ' + message, ...this.logs].slice(0, 18);
  }

  private debounceChange(value: string): void {
    this.words = value;
    clearTimeout(this.debounce);
    this.debounce = setTimeout(() => {
      if (this.emitted === value) return;
      this.emitted = value;
      this.note('防抖提交 · ' + (value || '空文本'));
    }, 600);
  }

  private throttledTap(): void {
    this.taps++;
    const now = Date.now();
    if (now < this.throttleUntil) return;
    this.throttleUntil = now + 700;
    this.dispatched++;
    this.note('节流触发 · 第 ' + this.dispatched + ' 次');
  }

  @Builder
  private action(text: string, click: () => void, primary: boolean = false) {
    Button(text, { type: ButtonType.Normal }).height(43).borderRadius(9).fontSize(14)
      .backgroundColor(primary ? this.palette.accent : this.palette.raised)
      .fontColor(primary ? this.palette.accentText : this.palette.accent).onClick(click);
  }

  @Builder
  private taskCard(id: string) {
    Column({ space: 7 }) {
      Text(this.rowTask(id).name).fontColor(this.palette.text).fontWeight(FontWeight.Bold).width('100%');
      Text(this.rowText(id)).fontColor(this.palette.muted).fontSize(13).width('100%');
      Row({ space: 8 }) {
        this.action(this.rowTask(id).state === 'active' ? '暂停' : this.rowTask(id).state === 'paused' ? '继续' : '开始',
          () => this.update(this.rowTask(id).state === 'active' ? 'pause' : 'start', id), true);
        this.action('重置', () => this.update('reset', id));
      }.width('100%');
    }.width('100%').padding(12).borderRadius(10).backgroundColor(this.palette.surface);
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        if (this.isWorker()) {
          Text('输入停止 600 毫秒再提交，重复文本不重复发出。').fontColor(this.palette.muted).fontSize(13);
          TextInput({ text: this.words, placeholder: '连续输入以观察防抖' }).width('100%').maxLength(80)
            .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => this.debounceChange(value));
          Text('最近提交 · ' + (this.emitted || '—')).fontColor(this.palette.text).fontSize(14);
          this.action('快速连点以观察节流', () => this.throttledTap(), true);
          Text('点按 ' + this.taps + ' 次 · 执行 ' + this.dispatched + ' 次').fontColor(this.palette.muted).fontSize(13);
        } else {
          Row({ space: 7 }) {
            this.action('全部开始', () => this.update('start'), true);
            this.action('全部暂停', () => this.update('pause'));
            this.action('全部重置', () => this.update('reset'));
          }.width('100%');
          ForEach(this.tasks.map(task => task.id), (id: string) => this.taskCard(id), (id: string) => id);
        }
        ForEach(this.logs, (line: string) => {
          Text(line).width('100%').fontColor(this.palette.muted).fontSize(13).padding(6);
        }, (line: string, index: number) => line + String(index));
      }.width('100%').alignItems(HorizontalAlign.Start).padding(16);
    }.width('100%').layoutWeight(1);
  }
}
