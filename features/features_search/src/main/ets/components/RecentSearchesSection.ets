import { AppConstants } from 'commons_lib';

@Component
export struct RecentSearchesSection {
  @Link recentSearches: string[];
  onSearchSelect: (search: string) => void = () => {};
  onClear: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text('Recent Searches')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppConstants.TEXT_PRIMARY)

        Blank()

        Text('Clear')
          .fontSize(12)
          .fontColor(AppConstants.PRIMARY_COLOR)
          .onClick(() => { this.onClear(); })
      }
      .width('100%')
      .margin({ bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.recentSearches, (search: string) => {
          Text(search)
            .fontSize(12)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(18)
            .margin({ right: 8, bottom: 8 })
            .onClick(() => { this.onSearchSelect(search); })
        }, (item: string) => item)
      }
      .width('100%')
      .margin({ bottom: 24 })
    }
  }
}
