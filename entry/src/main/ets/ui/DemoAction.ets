import { Palette, paletteFor } from 'jobs_demo';

@Component
export struct DemoAction {
  @Prop label: string = '';
  @Prop primary: boolean = false;
  @Prop active: boolean = true;
  @Prop palette: Palette = paletteFor('system', false);
  onTap: () => void = () => {};

  build() {
    Button(this.label, { type: ButtonType.Normal })
      .constraintSize({ minHeight: 43 }).padding({ left: 13, right: 13, top: 7, bottom: 7 })
      .fontSize(14).fontColor(this.primary ? this.palette.accentText : this.palette.accent)
      .backgroundColor(this.primary ? this.palette.accent : this.palette.surface).borderRadius(9)
      .enabled(this.active).opacity(this.active ? 1 : 0.5).onClick(() => this.onTap());
  }
}
