import { AppConstants, Cart, getRecommendedProducts, Product } from 'commons_lib';
import { IndexProductCard } from './IndexProductCard';

@Component
export struct IndexHomePage {
  @Link cart: Cart;
  @State products: Product[] = [];

  aboutToAppear(): void {
    this.products = getRecommendedProducts();
  }

  build() {
    Column() {
      Row() {
        Text('E-Shop')
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(AppConstants.TEXT_PRIMARY)
      }
      .width('100%').height(40).justifyContent(FlexAlign.Center).backgroundColor(AppConstants.SURFACE_COLOR)

      Scroll() {
        Column() {
          Row() {
            Text('Flash Sale').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#FFD700')
            Text(' - Limited Time!').fontSize(12).fontColor(AppConstants.TEXT_SECONDARY)
          }
          .width('100%').padding(8).backgroundColor('#2D2D2D').borderRadius(8).margin({ bottom: 8 })

          Text('Recommended')
            .fontSize(14).fontWeight(FontWeight.Medium).fontColor(AppConstants.TEXT_PRIMARY)
            .width('100%').margin({ bottom: 8 })

          ForEach(this.products, (product: Product) => {
            IndexProductCard({ product: product, cart: this.cart })
          }, (item: Product) => item.id.toString())
        }.padding(8)
      }
      .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)
    }
    .width('100%').height('100%')
  }
}
