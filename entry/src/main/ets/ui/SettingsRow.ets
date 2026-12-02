import { Palette, paletteFor } from 'jobs_demo';

@Component
export struct SettingsRow {
  @Prop label: string = '';
  @Prop accessory: string = '';
  @Prop palette: Palette = paletteFor('system', false);
  onSelect: () => void = () => {};

  build() {
    Button({ type: ButtonType.Normal }) {
      Row({ space: 8 }) {
        Text(this.label).fontSize(15).fontWeight(FontWeight.Medium).fontColor(this.palette.text)
          .layoutWeight(1).maxLines(3);
        Text(this.accessory).fontSize(this.accessory === '›' ? 23 : 13).accessibilityLevel('no')
          .fontColor(this.accessory === '›' ? this.palette.muted : this.palette.accent)
          .opacity(this.accessory === '›' ? 0.52 : 1);
      }.width('100%').alignItems(VerticalAlign.Center);
    }.width('100%').constraintSize({ minHeight: 51 }).padding({ left: 19, right: 20, top: 8, bottom: 8 })
      .backgroundColor(this.palette.raised).accessibilityText(this.label).onClick(() => this.onSelect());
  }
}
