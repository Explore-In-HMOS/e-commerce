import { AppConstants, Cart, CartItem } from 'commons_lib';

@Component
export struct CartScreen {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;

  build() {
    Column() {
      // Header
      Row() {
        Text('Shopping Cart')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)

        if (!this.cart.isEmpty()) {
          Text(`(${this.cart.getItemCount()} items)`)
            .fontSize(12)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .justifyContent(FlexAlign.Center)

      if (this.cart.isEmpty()) {
        // Empty cart state
        Column() {
          Image($r('app.media.icon_cart'))
            .width(64)
            .height(64)
            .fillColor(AppConstants.TEXT_SECONDARY)
            .margin({ bottom: 16 })

          Text('Your cart is empty')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.TEXT_PRIMARY)

          Text('Add items to get started')
            .fontSize(12)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 8 })

          Button('Start Shopping')
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.PRIMARY_COLOR)
            .borderRadius(20)
            .height(40)
            .margin({ top: 24 })
            .onClick(() => {
              // Navigate back to home
              this.pageInfos.clear();
              this.pageInfos.pushPathByName('Main', null);
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // Cart items
        Scroll() {
          Column() {
            this.freeShippingRow();
            this.trustBadgesRow();

            // Cart items list
            ForEach(this.cart.items, (item: CartItem) => {
              this.cartItemCard(item);
            }, (item: string, index: number) => item)

            // Order summary
            this.orderSummary();
          }
          .padding(12)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // Checkout bottom bar
        Column() {
          Row() {
            Column() {
              Text('Total')
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
              Text(`$${this.cart.getTotalPrice().toFixed(2)}`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.TEXT_PRIMARY)
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Button('Checkout')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .borderRadius(20)
              .height(44)
              .width(140)
              .onClick(() => {
                this.pageInfos.pushPathByName('Checkout', null);
              })
          }
          .width('100%')
          .padding(12)
        }
        .width('100%')
        .backgroundColor(AppConstants.SURFACE_COLOR)
        .shadow({ radius: 8, color: '#20000000', offsetY: -2 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  @Builder
  cartItemCard(item: CartItem) {
    Row() {
      // Product image placeholder
      Image(item.product.image)
        .width(60)
        .height(60)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      Column() {
        Text(item.product.name)
          .fontSize(12)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(`$${item.product.price.toFixed(2)}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)
          .margin({ top: 4 })

        // Quantity controls
        Row() {
          Button('-')
            .width(28)
            .height(28)
            .fontSize(16)
            .backgroundColor(AppConstants.BACKGROUND_COLOR)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .borderRadius(14)
            .onClick(() => {
              if (item.quantity > 1) {
                this.cart.updateQuantity(item.product.id, item.quantity - 1);
              }
            })

          Text(item.quantity.toString())
            .fontSize(14)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .margin({ left: 12, right: 12 })
            .width(24)
            .textAlign(TextAlign.Center)

          Button('+')
            .width(28)
            .height(28)
            .fontSize(16)
            .backgroundColor(AppConstants.PRIMARY_COLOR)
            .fontColor(Color.White)
            .borderRadius(14)
            .onClick(() => {
              this.cart.updateQuantity(item.product.id, item.quantity + 1);
            })
        }
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // Remove button
      Button() {
        Image($r('app.media.icon_trash'))
          .width(16)
          .height(16)
          .fillColor(AppConstants.ERROR_COLOR)
      }
      .width(32)
      .height(32)
      .backgroundColor('transparent')
      .onClick(() => {
        this.cart.removeItem(item.product.id);
      })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 8 })
  }

  @Builder
  freeShippingRow() {
    Row() {
      Image($r('app.media.icon_truck'))
        .width(18)
        .height(18)
        .fillColor(AppConstants.SUCCESS_COLOR)
        .margin({ right: 8 })

      Text('Free shipping and free returns')
        .fontSize(11)
        .fontColor(AppConstants.SUCCESS_COLOR)
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#E8F5E9')
    .borderRadius(8)
    .margin({ bottom: 12 })
  }

  @Builder
  trustBadgesRow() {
    Row() {
      this.trustBadge('Safe Pay');
      this.trustBadge('Secure');
      this.trustBadge('Protection');
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: 12 })
  }

  @Builder
  trustBadge(label: string) {
    Column() {
      Image($r('app.media.icon_shield'))
        .width(20)
        .height(20)
        .fillColor(AppConstants.PRIMARY_COLOR)

      Text(label)
        .fontSize(9)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .width('30%')
    .padding(6)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(8)
  }

  @Builder
  orderSummary() {
    Column() {
      Text('Order Summary')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 12 })

      this.summaryRow('Subtotal', `$${this.cart.getTotalPrice().toFixed(2)}`);
      this.summaryRow('Shipping', this.cart.getTotalPrice() >= 20 ? 'FREE' : '$4.99');
      this.summaryRow('Tax', '$' + (this.cart.getTotalPrice() * 0.08).toFixed(2));

      Divider()
        .margin({ top: 8, bottom: 8 })

      Row() {
        Text('Total')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)

        Blank()

        Text(`$${this.calculateTotal().toFixed(2)}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ top: 8 })
  }

  @Builder
  summaryRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(12)
        .fontColor(AppConstants.TEXT_SECONDARY)

      Blank()

      Text(value)
        .fontSize(12)
        .fontColor(value === 'FREE' ? AppConstants.SUCCESS_COLOR : AppConstants.TEXT_PRIMARY)
    }
    .width('100%')
    .margin({ bottom: 6 })
  }

  calculateTotal(): number {
    const subtotal = this.cart.getTotalPrice();
    const shipping = subtotal >= 20 ? 0 : 4.99;
    const tax = subtotal * 0.08;
    return subtotal + shipping + tax;
  }
}
