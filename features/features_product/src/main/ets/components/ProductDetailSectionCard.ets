import { AppConstants } from 'commons_lib';

@Component
export struct ProductDetailSectionCard {
  @Prop title: string = '';
  @BuilderParam content: () => void = this.emptyContent;

  @Builder
  emptyContent() {
    Blank()
  }

  build() {
    Column() {
      Text(this.title)
        .fontSize(12)
        .fontColor(AppConstants.DETAIL_TEXT_SECONDARY)
        .margin({ bottom: 10 })
        .alignSelf(ItemAlign.Start)
      this.content();
    }
    .width('90%')
    .padding({ top: 12, bottom: 12, left: 12, right: 12 })
    .borderRadius(12)
    .backgroundColor(AppConstants.DETAIL_CARD)
    .border({ width: 1, color: AppConstants.DETAIL_CARD_BORDER })
    .margin({ bottom: 20 })
  }
}
