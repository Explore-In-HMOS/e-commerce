import { AppConstants, Cart, Category } from 'commons_lib';

@Component
export struct IndexCategoriesPage {
  @Link cart: Cart;
  @State categories: Category[] = [];

  build() {
    Column() {
      Text('Categories')
        .fontSize(18).fontWeight(FontWeight.Bold).fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%').padding(12)

      Scroll() {
        Column() {
          ForEach(this.categories, (category: Category) => {
            Row() {
              Image(category.icon).width(32).height(32).fillColor(AppConstants.PRIMARY_COLOR)

              Column() {
                Text(category.name).fontSize(14).fontColor(AppConstants.TEXT_PRIMARY)
                Text(`${category.productCount} products`).fontSize(11).fontColor(AppConstants.TEXT_SECONDARY)
              }
              .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

              Image($r('app.media.icon_chevron_right')).width(16).height(16).fillColor(AppConstants.TEXT_SECONDARY)
            }
            .width('100%').padding(12).backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12).margin({ bottom: 8 })
          }, (item: Category) => item.id.toString())
        }.padding(8)
      }
      .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)
    }
    .width('100%').height('100%')
  }
}
