import { AppConstants } from 'commons_lib';

@Component
export struct SearchHeader {
  @Link searchQuery: string;
  @Link isListening: boolean;
  onSearch: () => void = () => {};
  onClear: () => void = () => {};
  onFilter: () => void = () => {};
  onVoiceSearch: () => void = () => {};
  activeFilterCount: number = 0;

  build() {
    Row() {
      Row() {
        Image($r('app.media.icon_search'))
          .width(18)
          .height(18)
          .fillColor(AppConstants.TEXT_SECONDARY)
          .margin({ right: 8 })

        TextInput({ placeholder: 'Search products...', text: this.searchQuery })
          .fontSize(14)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .placeholderColor(AppConstants.TEXT_SECONDARY)
          .backgroundColor(Color.Transparent)
          .layoutWeight(1)
          .onChange((value: string) => { this.searchQuery = value; })
          .onSubmit(() => { this.onSearch(); })

        if (this.searchQuery.length > 0) {
          Button() {
            Image($r('app.media.icon_close')).width(16).height(16).fillColor(AppConstants.TEXT_SECONDARY)
          }
          .width(28)
          .height(28)
          .backgroundColor('transparent')
          .onClick(() => { this.onClear(); })
        }
      }
      .layoutWeight(1)
      .height(47)
      .padding({ left: 12, right: 8 })
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .borderRadius(20)

      Button('Search')
        .fontSize(12)
        .fontColor(Color.White)
        .backgroundColor(AppConstants.PRIMARY_COLOR)
        .borderRadius(20)
        .height(40)
        .margin({ left: 8 })
        .onClick(() => { this.onSearch(); })

      Stack() {
        Button() {
          Image($r('app.media.icon_filter')).width(16).height(16).fillColor(Color.White)
        }
        .width(40)
        .height(40)
        .margin({ left: 8 })
        .backgroundColor('#FF6B00')
        .borderRadius(20)
        .onClick(() => { this.onFilter(); })

        if (this.activeFilterCount > 0) {
          Text(`${this.activeFilterCount}`)
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(8)
            .width(16)
            .height(16)
            .textAlign(TextAlign.Center)
            .position({ x: 30, y: -4 })
        }
      }

      Button() {
        Image($r('app.media.icon_voice'))
          .width(18)
          .height(18)
          .fillColor(this.isListening ? AppConstants.ERROR_COLOR : Color.White)
      }
      .width(40)
      .height(40)
      .margin({ left: 8 })
      .backgroundColor(this.isListening ? '#FBE9E7' : AppConstants.SURFACE_COLOR)
      .borderRadius(20)
      .onClick(() => { this.onVoiceSearch(); })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }
}
