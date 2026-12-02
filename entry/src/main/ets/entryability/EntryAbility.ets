import { Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import bundleManager from '@ohos.bundle.bundleManager';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want): void {
    this.applyCoverageRoute(want);
  }

  onNewWant(want: Want): void {
    this.applyCoverageRoute(want);
  }

  private applyCoverageRoute(want: Want): void {
    const route = want.parameters?.['jobsCoverageRoute'];
    if (typeof route !== 'string' || !/^[a-zA-Z0-9_.-]{1,120}$/.test(route)) {
      return;
    }
    try {
      const info = bundleManager.getBundleInfoForSelfSync(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      if (info.appInfo.debug) {
        AppStorage.setOrCreate<string>('jobsDemo.coverageRoute', '');
        AppStorage.setOrCreate<string>('jobsDemo.coverageRoute', route);
      }
    } catch {
      console.error('Unable to verify the debug bundle for Demo coverage');
    }
  }

  onConfigurationUpdate(configuration: Configuration): void {
    AppStorage.setOrCreate<boolean>('jobsDemo.systemDark',
      configuration.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    AppStorage.setOrCreate<string>('jobsDemo.systemLanguage', configuration.language ?? 'zh-Hans');
  }

  onForeground(): void {
    AppStorage.setOrCreate<boolean>('jobsDemo.foreground', true);
  }

  onBackground(): void {
    AppStorage.setOrCreate<boolean>('jobsDemo.foreground', false);
  }

  onWindowStageCreate(stage: window.WindowStage): void {
    this.onConfigurationUpdate(this.context.config);
    try {
      stage.loadContent('pages/Index').catch(() => { console.error('Failed to load the Jobs Demo page'); });
    } catch {
      console.error('Failed to load the Jobs Demo page');
    }
  }
}
