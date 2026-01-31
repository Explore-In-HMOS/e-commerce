import { AppConstants, Cart, CartItem } from 'commons_lib';

@Component
export struct IndexCartPage {
  @Link cart: Cart;

  build() {
    Column() {
      Text('Cart')
        .fontSize(18).fontWeight(FontWeight.Bold).fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%').padding(12)

      if (this.cart.isEmpty()) {
        Column() {
          Image($r('app.media.icon_cart')).width(60).height(60)
            .fillColor(AppConstants.TEXT_SECONDARY).margin({ bottom: 12 })
          Text('Your cart is empty').fontSize(14).fontColor(AppConstants.TEXT_SECONDARY)
          Text('Add items to get started').fontSize(12).fontColor(AppConstants.TEXT_SECONDARY).margin({ top: 4 })
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            ForEach(this.cart.items, (item: CartItem) => {
              Row() {
                Image(item.product.image).width(40).height(40).borderRadius(8)

                Column() {
                  Text(item.product.name)
                    .fontSize(12).fontColor(AppConstants.TEXT_PRIMARY)
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(`$${item.getTotalPrice().toFixed(2)}`)
                    .fontSize(12).fontColor(AppConstants.PRIMARY_COLOR)
                }
                .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 8 })

                Row() {
                  Button('-').width(24).height(24).fontSize(14)
                    .backgroundColor(AppConstants.SURFACE_COLOR).fontColor(AppConstants.TEXT_PRIMARY)
                    .onClick(() => { this.cart.updateQuantity(item.product.id, item.quantity - 1); })

                  Text(item.quantity.toString())
                    .fontSize(12).fontColor(AppConstants.TEXT_PRIMARY).margin({ left: 8, right: 8 })

                  Button('+').width(24).height(24).fontSize(14)
                    .backgroundColor(AppConstants.PRIMARY_COLOR).fontColor(Color.White)
                    .onClick(() => { this.cart.updateQuantity(item.product.id, item.quantity + 1); })
                }
              }
              .width('100%').padding(8).backgroundColor(AppConstants.SURFACE_COLOR)
              .borderRadius(12).margin({ bottom: 8 })
            }, (item: CartItem) => item.product.id.toString())
          }.padding(8)
        }
        .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)

        Column() {
          Row() {
            Text('Total:').fontSize(14).fontColor(AppConstants.TEXT_SECONDARY)
            Text(`$${this.cart.getTotalPrice().toFixed(2)}`)
              .fontSize(16).fontWeight(FontWeight.Bold).fontColor(AppConstants.TEXT_PRIMARY)
          }
          .width('100%').justifyContent(FlexAlign.SpaceBetween).margin({ bottom: 8 })

          Button('Checkout')
            .width('100%').height(40).fontSize(14)
            .backgroundColor(AppConstants.PRIMARY_COLOR).fontColor(Color.White).borderRadius(20)
        }
        .width('100%').padding(12).backgroundColor(AppConstants.SURFACE_COLOR)
      }
    }
    .width('100%').height('100%')
  }
}
