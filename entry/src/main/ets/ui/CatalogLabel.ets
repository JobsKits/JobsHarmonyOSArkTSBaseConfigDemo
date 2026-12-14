import { paletteFor } from 'jobs_demo';

@Component
export struct CatalogLabel {
  @Prop @Watch('updateAnimation') text: string = '';
  @Prop @Watch('updateAnimation') strategy: string = '连续跑马灯';
  @Prop foreground: string = paletteFor('light', false).text;
  @Prop labelFontSize: number = 16;
  @Prop weight: FontWeight = FontWeight.Medium;
  @State private viewport: number = 0;
  @State private naturalWidth: number = 0;
  @State private translationX: number = 0;

  private updateAnimation(): void {
    this.translationX = 0;
    if (this.strategy !== '左右来回滚动' || this.viewport <= 0) return;
    const context = this.getUIContext();
    const measured = context.getMeasureUtils().measureTextSize({
      textContent: this.text,
      fontWeight: this.weight,
      fontSize: this.labelFontSize
    });
    this.naturalWidth = measured.width ? context.px2vp(Number(measured.width)) + 3 : this.viewport;
    const distance = this.naturalWidth - this.viewport;
    if (distance <= 0) return;
    context.animateTo({
      duration: Math.max(1400, distance * 24),
      iterations: -1,
      playMode: PlayMode.Alternate,
      curve: Curve.EaseInOut
    }, () => { this.translationX = -distance; });
  }

  private overflow(): TextOverflow {
    if (this.strategy === '一般模式' || this.strategy === '缩小字体模式') return TextOverflow.Clip;
    if (this.strategy === '连续跑马灯') return TextOverflow.MARQUEE;
    return TextOverflow.Ellipsis;
  }

  build() {
    if (this.strategy === '左右来回滚动') {
      Stack({ alignContent: Alignment.Start }) {
        Text(this.text).fontSize(this.labelFontSize).fontWeight(this.weight).fontColor(this.foreground)
          .maxLines(1).width(Math.max(this.naturalWidth, this.viewport)).translate({ x: this.translationX });
      }.width('100%').constraintSize({ minHeight: this.labelFontSize + 6 }).clip(true)
        .onAreaChange((_previous: Area, current: Area) => {
          const width = Number(current.width);
          if (this.viewport !== width) {
            this.viewport = width;
            this.updateAnimation();
          }
        });
    } else {
      Text(this.text).fontSize(this.labelFontSize).fontWeight(this.weight).fontColor(this.foreground).width('100%')
        .maxLines(this.strategy === '一般模式' ? 3 : 1).textOverflow({ overflow: this.overflow() })
        .minFontSize(this.strategy === '缩小字体模式' ? this.labelFontSize * 0.72 : this.labelFontSize)
        .maxFontSize(this.labelFontSize);
    }
  }
}
