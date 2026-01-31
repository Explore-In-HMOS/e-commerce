import { AppConstants } from 'commons_lib';

@Component
export struct RecentSearches {
  @Prop searchedItems: string[] = [];
  onItemClick: (item: string) => void = () => {};
  onClear: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text('RECENT')
          .fontColor(AppConstants.TEXT_SECONDARY)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .letterSpacing(2)

        Blank()

        if (this.searchedItems.length > 0) {
          Text('Clear')
            .fontSize(11)
            .fontColor(AppConstants.PRIMARY_COLOR)
            .onClick(() => {
              this.onClear();
            })
        }
      }
      .width('100%')
      .margin({ bottom: 8 })

      if (this.searchedItems.length === 0) {
        Text('No recent searches')
          .fontSize(12)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 8 })
      } else {
        ForEach(this.searchedItems, (searchItem: string) => {
          Row() {
            Image($r('app.media.icon_history'))
              .width(14)
              .height(14)
              .fillColor(AppConstants.TEXT_SECONDARY)

            Text(searchItem)
              .fontSize(13)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .margin({ left: 10 })
              .layoutWeight(1)

            Image($r('app.media.icon_chevron_right'))
              .width(12)
              .height(12)
              .fillColor(AppConstants.TEXT_SECONDARY)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .onClick(() => {
            this.onItemClick(searchItem);
          })
        }, (item: string, index: number) => item)
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
  }
}
