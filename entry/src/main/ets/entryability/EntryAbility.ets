import { Configuration, ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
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
