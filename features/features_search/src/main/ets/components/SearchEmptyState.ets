import { AppConstants } from 'commons_lib';

@Component
export struct SearchEmptyState {
  searchQuery: string = '';
  isLoading: boolean = false;

  build() {
    if (this.isLoading) {
      Column() {
        LoadingProgress().width(40).height(40)
        Text('Searching...').fontSize(12).fontColor(AppConstants.TEXT_SECONDARY).margin({ top: 8 })
      }
      .width('100%')
      .height(200)
      .justifyContent(FlexAlign.Center)
    } else {
      Column() {
        Image($r('app.media.icon_search'))
          .width(48)
          .height(48)
          .fillColor(AppConstants.TEXT_SECONDARY)

        Text('No results found')
          .fontSize(14)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .margin({ top: 12 })

        Text(`We couldn't find any products matching ` + this.searchQuery)
          .fontSize(12)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 4 })
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(200)
      .justifyContent(FlexAlign.Center)
    }
  }
}
