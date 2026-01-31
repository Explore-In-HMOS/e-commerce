import { AppConstants } from 'commons_lib';

@Component
export struct SearchSuggestions {
  @Prop suggestions: string[] = [];
  @State selectedIndex: number | null = null;
  onSuggestionClick: (suggestion: string) => void = () => {};

  build() {
    Column() {
      Text('SUGGESTED')
        .fontColor(AppConstants.TEXT_SECONDARY)
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .letterSpacing(2)
        .width('100%')
        .margin({ bottom: 10 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.suggestions, (suggestion: string, index: number) => {
          Button({ type: ButtonType.Normal }) {
            Text(suggestion)
              .fontSize(12)
              .fontColor(this.isSelected(index) ? AppConstants.TEXT_PRIMARY : AppConstants.TEXT_SECONDARY)
          }
          .backgroundColor(AppConstants.BACKGROUND_COLOR)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .margin({ right: 8, bottom: 8 })
          .border({
            width: 1,
            color: this.isSelected(index) ? AppConstants.PRIMARY_COLOR : AppConstants.SURFACE_COLOR,
            radius: 20
          })
          .onClick(() => {
            if (this.selectedIndex === index) {
              this.selectedIndex = null;
            } else {
              this.selectedIndex = index;
              this.onSuggestionClick(suggestion);
            }
          })
        }, (item: string, index: number) => item)
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
  }

  private isSelected(index: number): boolean {
    return this.selectedIndex === index;
  }
}
