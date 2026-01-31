import { Cart, CartItem } from 'commons_lib';

// Wearable Cart Page
@Component
export struct WearableCartPage {
  @Link cart: Cart;

  onBack: () => void = () => {
  };

  onCheckout: () => void = () => {
  };

  @Builder
  wearableHeader(title: string) {
    Row() {
      Blank().height('100%').width('20%')
      Button() {
        Text('<')
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width(36)
      .height(36)
      .backgroundColor('#1A1A2E')
      .borderRadius(18)
      .onClick(() => {
        this.onBack();
      })

      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .layoutWeight(0.3)
        .textAlign(TextAlign.Start)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ left: '9vp' })

      Column().width(16)
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .height(48)
    .padding({ left: 8, right: 8 })
  }

  build() {
    Column() {

      this.wearableHeader('Cart');

      if (this.cart.isEmpty()) {
        Column() {
          Text('Cart is empty')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            ForEach(this.cart.items, (item: CartItem) => {
              Row() {
                Image(item.product.image)
                  .width(40)
                  .height(40)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)

                Column() {
                  Text(item.product.name)
                    .fontSize(11)
                    .fontColor(Color.White)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row() {
                    Text(`$` + item.getTotalPrice().toFixed(2))
                      .fontSize(12)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#4ECDC4')

                    Text(` x` + item.quantity.toString())
                      .fontSize(10)
                      .fontColor('#666666')
                  }
                  .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 8 })
              }
              .width('100%')
              .padding(10)
              .backgroundColor('#1A1A2E')
              .borderRadius(10)
              .margin({ bottom: 6 })
            }, (item: string, index: number) => item)
          }
          .padding(8)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        Column() {
          Row() {
            Text('Total:')
              .fontSize(12)
              .fontColor('#666666')
            Text(` $` + this.cart.getTotalPrice().toFixed(2))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
          .margin({ bottom: 8 })

          Button('Checkout')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#4ECDC4')
            .fontColor('#0D0D0D')
            .borderRadius(22)
            .onClick(() => {
              this.onCheckout();
            })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#1A1A2E')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D0D0D')
  }
}
