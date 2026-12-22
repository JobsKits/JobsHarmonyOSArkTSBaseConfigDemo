import { webview } from '@kit.ArkWeb';

@Component
export struct JobsRemoteKitsLab {
  private controller: webview.WebviewController = new webview.WebviewController();

  private isPackagedPage(url: string): boolean {
    return url === 'resource:/RAWFILE/jobsremote.html' || url === 'resource://rawfile/jobsremote.html';
  }

  build() {
    Column() {
      Web({ src: $rawfile('jobsremote.html'), controller: this.controller })
        .javaScriptAccess(true)
        .fileAccess(false)
        .domStorageAccess(false)
        .blockNetwork(true)
        .onLoadIntercept(event => !this.isPackagedPage(event.data.getRequestUrl()))
        .width('100%').height('100%')
    }.width('100%').layoutWeight(1)
  }
}
