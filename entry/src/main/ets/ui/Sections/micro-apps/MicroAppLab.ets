import { webview } from '@kit.ArkWeb';
import { DemoPreferences, Palette, paletteFor } from 'jobs_demo';

const pageName = 'microapp-lesson.html';
const proxyName = 'jobsLab';
const pagePermission =
  '{"javascriptProxyPermission":{"urlPermissionList":[{"scheme":"resource","host":"rawfile","port":"","path":"/' +
  pageName + '"}]}}';

interface LessonReply {
  ok: boolean;
  message: string;
}

class LessonBridge {
  private readonly handle: (action: string, value: string) => LessonReply;

  constructor(handle: (action: string, value: string) => LessonReply) {
    this.handle = handle;
  }

  postMessage(action: string, value: string): string {
    return JSON.stringify(this.handle(action, value));
  }
}

@Component
export struct MicroAppLab {
  @Prop @Watch('applyTheme') palette: Palette = paletteFor('system', false);
  preferences?: DemoPreferences;
  @State private log: string = '等待本地微应用加载。';
  @State private ready: boolean = false;
  private attached: boolean = false;
  private controller: webview.WebviewController = new webview.WebviewController();
  private bridge: LessonBridge = new LessonBridge((action: string, value: string) => this.handleMessage(action, value));

  aboutToDisappear(): void {
    this.ready = false;
    if (!this.attached) {
      return;
    }
    try {
      this.controller.deleteJavaScriptRegister(proxyName);
    } catch {
      console.warn('The local micro-app Web controller was already detached');
    }
    this.attached = false;
  }

  private finish(ok: boolean, message: string): LessonReply {
    this.log = message;
    return { ok, message };
  }

  private handleMessage(action: string, value: string): LessonReply {
    if (action === 'getHostInfo') {
      return this.finish(true, 'HarmonyOS 宿主已响应。允许 getHostInfo 和 saveDraft。');
    }
    if (action !== 'saveDraft') {
      return this.finish(false, '已拒绝。该调用不在宿主白名单内。');
    }
    if (typeof value !== 'string' || !value.trim() || value.length > 140) {
      return this.finish(false, '已拒绝。草稿需包含 1–140 个字符。');
    }
    if (!this.preferences?.save('microApp.draft', value)) {
      return this.finish(false, '保存草稿失败。');
    }
    return this.finish(true, '草稿已保存到宿主。');
  }

  private evaluate(script: string): void {
    if (this.ready) {
      this.controller.runJavaScript(script).catch(() => {
        this.log = '无法调用本地微应用。';
      });
    }
  }

  private applyTheme(): void {
    const background = this.palette.background;
    const theme = background.toLowerCase() === paletteFor('dark', true).background.toLowerCase() ? 'dark' : 'light';
    this.evaluate('document.documentElement.dataset.theme = ' + JSON.stringify(theme));
  }

  private call(action: string): void {
    this.evaluate('window.callHost(' + JSON.stringify(action) + ', "")');
  }

  private reloadPage(): void {
    if (this.attached) {
      this.log = '正在重新加载业务包。';
      this.controller.refresh();
    }
  }

  private isLocalLesson(url: string): boolean {
    return url === 'resource:/RAWFILE/' + pageName || url === 'resource://rawfile/' + pageName;
  }

  @Builder
  private button(title: string, action: () => void) {
    Button(title, { type: ButtonType.Normal })
      .height(44).width('100%').borderRadius(10).fontSize(15).fontWeight(FontWeight.Medium)
      .fontColor(this.palette.text).backgroundColor(this.palette.surface)
      .enabled(this.ready).onClick(action);
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('直接联调｜读取宿主信息，再测试未授权调用和错误参数。也可以在网页输入 1–140 字并保存草稿，结果会同时显示在网页和原生日志。')
          .width('100%').fontSize(15).fontColor(this.palette.text);
        Text('接入自己的网页｜以 microapp-lesson.html 为模板，把页面及资源打进业务包。网页负责界面和参数，宿主负责白名单校验和草稿存储。')
          .width('100%').fontSize(15).fontColor(this.palette.text);
        Text('消息约定｜JS 调用 jobsLab.postMessage(action, value)。宿主返回 JSON，网页通过 window.receiveNative 处理回包。')
          .width('100%').fontSize(15).fontColor(this.palette.text);
        this.button('JS → Native：读取宿主信息', () => this.call('getHostInfo'));
        this.button('测试拒绝：越权读取通讯录', () => this.call('readContacts'));
        this.button('JS 提交错误草稿参数', () => this.call('saveDraft'));
        this.button('重新加载业务包', () => this.reloadPage());
        Web({ src: $rawfile('microapp-lesson.html'), controller: this.controller })
          .width('100%').height(270).borderRadius(10)
          .javaScriptAccess(true).fileAccess(false).blockNetwork(true)
          .javaScriptProxy({
            object: this.bridge, name: proxyName, methodList: ['postMessage'],
            controller: this.controller, permission: pagePermission
          })
          .onControllerAttached(() => { this.attached = true; })
          .onLoadIntercept(event => !this.isLocalLesson(event.data.getRequestUrl()))
          .onPageBegin(() => { this.ready = false; })
          .onPageEnd(event => {
            this.ready = this.isLocalLesson(event.url);
            if (!this.ready) {
              this.log = '本地微应用加载失败。';
              return;
            }
            this.log = '微应用加载完成。';
            this.applyTheme();
            const draft = this.preferences?.string('microApp.draft') ?? '';
            if (draft) {
              this.evaluate('document.getElementById("draft").value = ' + JSON.stringify(draft));
            }
          });
        Text(this.log).width('100%').fontSize(14).fontColor(this.palette.text)
          .padding(12).borderRadius(8).backgroundColor(this.palette.surface);
      }.width('100%').padding(16);
    }.width('100%').layoutWeight(1);
  }
}
