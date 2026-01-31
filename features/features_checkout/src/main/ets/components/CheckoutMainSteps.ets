import { AppConstants, Cart, CartItem } from 'commons_lib';

export interface AddressInfo {
  id: number;
  label: string;
  address: string;
}

export interface PaymentMethod {
  id: number;
  label: string;
  icon: Resource;
  lastFour: string;
}

@Component
export struct CheckoutOrderSummaryStep {
  @Link cart: Cart;

  build() {
    Column() {
      Text(`Items (${this.cart.getItemCount().toString()})`)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 8 })

      ForEach(this.cart.items, (item: CartItem) => {
        Row() {
          Image(item.product.image)
            .width(36)
            .height(36)
            .borderRadius(8)

          Column() {
            Text(item.product.name)
              .fontSize(12)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(`x${item.quantity.toString()}`)
              .fontSize(11)
              .fontColor(AppConstants.TEXT_SECONDARY)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 8 })

          Text(`$${item.getTotalPrice().toFixed(2)}`)
            .fontSize(12)
            .fontColor(AppConstants.TEXT_PRIMARY)
        }
        .width('100%')
        .padding(8)
        .backgroundColor(AppConstants.SURFACE_COLOR)
        .borderRadius(8)
        .margin({ bottom: 6 })
      }, (item: string, index: number) => item)
    }
  }
}

@Component
export struct CheckoutAddressStep {
  @Prop addresses: AddressInfo[] = [];
  @Prop selectedAddress: number = 0;
  onSelect: (id: number) => void = () => {};

  build() {
    Column() {
      Text('Delivery Address')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 8 })

      ForEach(this.addresses, (addr: AddressInfo) => {
        Row() {
          Radio({ value: addr.id.toString(), group: 'address' })
            .checked(this.selectedAddress === addr.id)
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.onSelect(addr.id);
              }
            })

          Column() {
            Text(addr.label)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppConstants.TEXT_PRIMARY)

            Text(addr.address)
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 8 })
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.selectedAddress === addr.id ? '#1A3D1A' : AppConstants.SURFACE_COLOR)
        .borderRadius(12)
        .margin({ bottom: 8 })
        .onClick(() => {
          this.onSelect(addr.id);
        })
      }, (item: string, index: number) => item)

      Button('+ Add New Address')
        .width('100%')
        .height(40)
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .fontColor(AppConstants.PRIMARY_COLOR)
        .borderRadius(20)
        .margin({ top: 8 })
    }
  }
}

@Component
export struct CheckoutPaymentStep {
  @Prop paymentMethods: PaymentMethod[] = [];
  @Prop selectedPayment: number = 0;
  onSelect: (id: number) => void = () => {};

  build() {
    Column() {
      Text('Payment Method')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 8 })

      ForEach(this.paymentMethods, (method: PaymentMethod) => {
        Row() {
          Image(method.icon)
            .width(32)
            .height(20)

          Column() {
            Text(method.label)
              .fontSize(14)
              .fontColor(AppConstants.TEXT_PRIMARY)

            if (method.lastFour.length > 0) {
              Text(`****${method.lastFour}`)
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
            }
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })

          Radio({ value: method.id.toString(), group: 'payment' })
            .checked(this.selectedPayment === method.id)
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.onSelect(method.id);
              }
            })
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.selectedPayment === method.id ? '#1A3D1A' : AppConstants.SURFACE_COLOR)
        .borderRadius(12)
        .margin({ bottom: 8 })
        .onClick(() => {
          this.onSelect(method.id);
        })
      }, (item: string, index: number) => item)
    }
  }
}

@Component
export struct CheckoutProcessingView {
  build() {
    Column() {
      LoadingProgress()
        .width(48)
        .height(48)
        .color(AppConstants.PRIMARY_COLOR)

      Text('Processing Payment...')
        .fontSize(16)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .margin({ top: 16 })

      Text('Please wait')
        .fontSize(14)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct CheckoutOrderSuccessView {
  @Prop orderId: string = '';
  onContinue: () => void = () => {};

  build() {
    Column() {
      Circle()
        .width(64)
        .height(64)
        .fill(AppConstants.SUCCESS_COLOR)

      Text('Order Placed!')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .margin({ top: 16 })

      Text(`Order #${this.orderId}`)
        .fontSize(14)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .margin({ top: 8 })

      Text('Thank you for your purchase')
        .fontSize(14)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .margin({ top: 4 })

      Column() {
        Button('Track Order')
          .width('100%')
          .height(40)
          .fontSize(14)
          .backgroundColor(AppConstants.PRIMARY_COLOR)
          .fontColor(Color.White)
          .borderRadius(20)
          .margin({ bottom: 8 })

        Button('Continue Shopping')
          .width('100%')
          .height(40)
          .fontSize(14)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .borderRadius(20)
          .onClick(() => {
            this.onContinue();
          })
      }
      .width('100%')
      .padding(16)
      .margin({ top: 24 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding(16)
  }
}
