import { webSocket } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { NetworkResult, NetworkRun, Palette, acceptsJson, availableMethods, localResponse, paletteFor } from 'jobs_demo';

@Component
export struct NetworkLab {
  @Prop demoId: string = '';
  @Prop palette: Palette = paletteFor('system', false);
  @State private method: string = 'GET';
  @State private url: string = 'https://httpbin.org/anything';
  @State private socketUrl: string = 'ws://192.168.1.15:8765';
  @State private draft: string = '';
  @State private requestBody: string = '{"name":"Jobs","client":"HarmonyOS"}';
  @State private busy: boolean = false;
  @State private socketState: string = '未连接';
  @State private status: string = '';
  @State private logs: string[] = [];
  @State private responses: NetworkResult[] = [];
  private nativeRun?: NetworkRun;
  private socket?: webSocket.WebSocket;
  private localTask: number = -1;
  private connectTimeout: number = -1;

  aboutToAppear(): void {
    if (this.demoId.startsWith('YTKNetworkDemoVC.')) this.method = this.demoId.split('.')[1];
  }

  aboutToDisappear(): void {
    this.cancelRequest();
    this.disconnectSocket();
  }

  private fixture(): boolean {
    return this.demoId === 'JobsNetworkingDemoVC';
  }

  private batch(): boolean {
    return this.demoId === 'JobsNetworkingListDemoVC.concurrentRequests';
  }

  private fixedMethod(): boolean {
    return this.demoId.startsWith('YTKNetworkDemoVC.') || this.demoId === 'JobsNetworkingListDemoVC.requestAPI' || this.batch();
  }

  private cancelRequest(): void {
    if (!this.busy) return;
    this.nativeRun?.cancel();
    this.nativeRun = undefined;
    clearTimeout(this.localTask);
    this.busy = false;
    this.status = '请求已取消';
  }

  private runFixture(fail: boolean): void {
    this.busy = true;
    this.responses = [];
    this.status = '执行本地响应';
    const started = Date.now();
    const method = this.method;
    const body = this.requestBody;
    this.localTask = setTimeout(() => {
      const response = localResponse(method, body, fail);
      response.milliseconds = Date.now() - started;
      this.responses = [response];
      this.status = '本地样例执行完成';
      this.busy = false;
    }, 350);
  }

  private async runNetwork(): Promise<void> {
    if (this.busy) return;
    const target = this.url.trim();
    if (!/^https:\/\/[^/\s@]+(?:[/?#]\S*)?$/i.test(target)) {
      this.status = '请输入有效的 HTTPS 地址';
      return;
    }
    if (acceptsJson(this.method)) {
      try {
        JSON.parse(this.requestBody);
      } catch {
        this.status = '请求体需要有效 JSON';
        return;
      }
    }
    const run = new NetworkRun();
    this.nativeRun = run;
    this.busy = true;
    this.responses = [];
    this.status = this.batch() ? '3 个请求并行执行' : '请求中';
    try {
      const cleanTarget = target.split('#')[0];
      if (this.batch()) {
        const separator = cleanTarget.includes('?') ? '&' : '?';
        const responses = await Promise.all([1, 2, 3].map(job =>
          run.request(cleanTarget + separator + 'jobs_demo_request=' + job, 'GET', '', true)));
        if (this.nativeRun === run) this.responses = responses;
      } else {
        const response = await run.request(cleanTarget, this.method, this.requestBody, true);
        if (this.nativeRun === run) this.responses = [response];
      }
      if (this.nativeRun === run) this.status = '已收到 ' + String(this.responses.length) + ' 个响应';
    } catch (error) {
      if (this.nativeRun === run) {
        const failure = error as BusinessError;
        this.status = '请求失败 · ' + String(failure.code ?? '') + ' ' + (failure.message || '');
      }
    } finally {
      run.cancel();
      if (this.nativeRun === run) {
        this.nativeRun = undefined;
        this.busy = false;
      }
    }
  }

  private addLog(message: string): void {
    this.logs = [...this.logs, new Date().toLocaleTimeString() + ' · ' + message].slice(-24);
  }

  private disconnectSocket(): void {
    const socket = this.socket;
    this.socket = undefined;
    clearTimeout(this.connectTimeout);
    if (socket) {
      try {
        socket.off('open');
        socket.off('close');
        socket.off('message');
        socket.off('error');
      } catch {}
      try { socket.close().catch(() => {}); } catch {}
    }
    this.socketState = '未连接';
  }

  private isSocketTarget(target: string): boolean {
    if (/^wss:\/\/[^/?#\s@]+(?:[/?][^#\s]*)?$/.test(target)) return true;
    const address = /^ws:\/\/([0-9]{1,3}(?:\.[0-9]{1,3}){3})(?::[0-9]{1,5})?(?:[/?][^#\s]*)?$/.exec(target);
    if (!address) return false;
    const parts = address[1].split('.');
    if (parts.some(part => Number(part) > 255 || (part.length > 1 && part.startsWith('0')))) return false;
    const first = Number(parts[0]);
    const second = Number(parts[1]);
    return first === 10 || first === 127 || (first === 172 && second >= 16 && second <= 31) ||
      (first === 192 && second === 168) || (first === 169 && second === 254);
  }

  private openSocket(): void {
    if (this.socket) return;
    const target = this.socketUrl.trim();
    if (!this.isSocketTarget(target)) {
      this.status = '请输入局域网 IPv4 的 ws:// 地址或有效的 wss:// 地址';
      return;
    }
    this.status = '';
    try {
      const socket = webSocket.createWebSocket();
      this.socket = socket;
      this.socketState = '连接中';
      socket.on('open', (error) => {
        if (this.socket !== socket) return;
        clearTimeout(this.connectTimeout);
        if (error) {
          this.addLog('连接失败 · ' + error.message);
          this.disconnectSocket();
          return;
        }
        this.socketState = '已连接';
        this.addLog('连接已建立');
      });
      socket.on('message', (error, data) => {
        if (this.socket !== socket) return;
        if (error) {
          this.addLog('接收失败 · ' + error.message);
          return;
        }
        const message = typeof data === 'string' ? data : util.TextDecoder.create('utf-8').decodeToString(new Uint8Array(data));
        this.addLog('收到 · ' + message.slice(0, 1800));
      });
      socket.on('close', (error, data) => {
        if (this.socket !== socket) return;
        this.addLog('连接已关闭 · ' + (error ? error.message : String(data.code)));
        this.disconnectSocket();
      });
      socket.on('error', error => {
        if (this.socket !== socket) return;
        this.addLog('连接错误 · ' + String(error.code) + ' ' + error.message);
        this.disconnectSocket();
      });
      this.connectTimeout = setTimeout(() => {
        if (this.socket === socket && this.socketState !== '已连接') {
          this.addLog('连接超时');
          this.disconnectSocket();
        }
      }, 10000);
      socket.connect(target).catch((error: BusinessError) => {
        if (this.socket !== socket) return;
        this.addLog('连接失败 · ' + error.message);
        this.disconnectSocket();
      });
    } catch {
      this.status = '无法创建 WebSocket';
      this.disconnectSocket();
    }
  }

  private sendSocket(): void {
    const socket = this.socket;
    const message = this.draft;
    if (!socket || this.socketState !== '已连接' || !message.trim()) return;
    try {
      socket.send(message).then(success => {
        if (this.socket !== socket) return;
        this.addLog(success ? '发送 · ' + message : '发送失败');
        if (success && this.draft === message) this.draft = '';
      }).catch((error: BusinessError) => {
        if (this.socket === socket) this.addLog('发送失败 · ' + error.message);
      });
    } catch {
      this.addLog('发送失败');
    }
  }

  @Builder
  private action(label: string, click: () => void, primary: boolean = false, enabled: boolean = true) {
    Button(label, { type: ButtonType.Normal }).height(43)
      .fontColor(primary ? this.palette.accentText : this.palette.accent)
      .backgroundColor(primary ? this.palette.accent : this.palette.surface).borderRadius(9)
      .enabled(enabled).opacity(enabled ? 1 : .5).onClick(click);
  }

  @Builder
  private socketPanel() {
    Text('同一局域网内，填写电脑终端显示的地址再连接。').fontSize(13)
      .width('100%').fontColor(this.palette.muted);
    Text(this.socketState).width('100%').fontColor(this.palette.accent).fontWeight(FontWeight.Bold);
    TextInput({ text: this.socketUrl, placeholder: 'WebSocket 地址' }).width('100%')
      .fontColor(this.palette.text).backgroundColor(this.palette.surface).maxLength(1024)
      .enabled(this.socketState === '未连接')
      .onChange(value => { this.socketUrl = value; });
    TextInput({ text: this.draft, placeholder: '输入待发送消息' }).width('100%').maxLength(1800)
      .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => { this.draft = value; })
      .onSubmit(() => this.sendSocket());
    Row({ space: 8 }) {
      this.action('连接', () => this.openSocket(), true, this.socketState === '未连接');
      this.action('断开', () => { this.disconnectSocket(); this.addLog('主动断开'); }, false, this.socketState !== '未连接');
      this.action('发送', () => this.sendSocket(), false, this.socketState === '已连接' && !!this.draft.trim());
    }.width('100%');
    ForEach(this.logs, (line: string) => {
      Text(line).width('100%').fontColor(this.palette.text).fontSize(12).padding(8).backgroundColor(this.palette.surface)
        .copyOption(CopyOptions.LocalDevice);
    }, (line: string, index: number) => String(index) + line);
  }

  @Builder
  private httpPanel() {
    if (this.fixture()) {
      Text('本地样例离线执行。GET 返回内置列表，POST 校验并回显 JSON。').fontColor(this.palette.muted).fontSize(13);
    } else {
      TextInput({ text: this.url, placeholder: 'HTTPS URL' }).width('100%').maxLength(1500).enabled(!this.busy)
        .fontColor(this.palette.text).backgroundColor(this.palette.surface).onChange(value => { this.url = value; });
    }
    if (this.fixedMethod()) {
      Text(this.method).fontSize(16).fontColor(this.palette.accent).fontWeight(FontWeight.Bold);
    } else {
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.fixture() ? ['GET', 'POST'] : availableMethods, (method: string) => {
          this.action(method, () => { this.method = method; }, this.method === method, !this.busy);
        }, (method: string) => method);
      }.width('100%');
    }
    if (acceptsJson(this.method)) {
      TextArea({ text: this.requestBody, placeholder: 'JSON 请求体' }).width('100%').height(96).maxLength(2048)
        .fontColor(this.palette.text).backgroundColor(this.palette.surface).enabled(!this.busy)
        .onChange(value => { this.requestBody = value; });
    }
    Row({ space: 8 }) {
      if (this.fixture()) {
        this.action('运行本地样例', () => this.runFixture(false), true, !this.busy);
        this.action('模拟错误', () => this.runFixture(true), false, !this.busy);
      } else {
        this.action(this.batch() ? '发送三组并发请求' : '发送请求', () => { void this.runNetwork(); }, true, !this.busy);
      }
      if (this.busy) this.action('取消', () => this.cancelRequest());
    }.width('100%');
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        if (this.demoId === 'JobsWebSocketDemoVC') this.socketPanel();
        else this.httpPanel();
        if (this.status) Text(this.status).width('100%').fontSize(13).fontColor(this.palette.muted);
        ForEach(this.responses, (response: NetworkResult) => {
          Column({ space: 7 }) {
            Text(response.method + ' · ' + response.status + ' · ' + response.milliseconds + ' ms')
              .fontColor(this.palette.accent).fontSize(16).fontWeight(FontWeight.Bold).width('100%');
            Text(response.headers).width('100%').fontSize(12).fontColor(this.palette.muted)
              .copyOption(CopyOptions.LocalDevice);
            Text(response.body || '无响应正文').width('100%').fontColor(this.palette.text).fontSize(13)
              .copyOption(CopyOptions.LocalDevice);
          }.width('100%').padding(12).borderRadius(12).backgroundColor(this.palette.surface);
        }, (response: NetworkResult, index: number) => String(index) + ':' + response.method + ':' + response.status);
      }.width('100%').padding(16).alignItems(HorizontalAlign.Start);
    }.width('100%').layoutWeight(1);
  }
}
