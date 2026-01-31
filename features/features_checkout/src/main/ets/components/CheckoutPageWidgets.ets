import { AppConstants, Cart, CartItem, Address } from 'commons_lib';

@Component
export struct CheckoutItemsPreview {
  @Link cart: Cart;

  build() {
    if (!this.cart.isEmpty()) {
      Column() {
        Row() {
          Text('Items')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.TEXT_PRIMARY)

          Blank()

          Text(`${this.cart.getItemCount().toString()} total`)
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)
        }
        .width('100%')
        .margin({ bottom: 8 })

        List({ space: 8 }) {
          ForEach(this.cart.items, (item: CartItem) => {
            ListItem() {
              Row() {
                Image(item.product.image)
                  .width(50)
                  .height(50)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)

                Column() {
                  Text(item.product.name)
                    .fontSize(12)
                    .fontColor(AppConstants.TEXT_PRIMARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(`Qty: ${item.quantity.toString()}`)
                    .fontSize(10)
                    .fontColor(AppConstants.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 10 })
              }
            }
          }, (item: string, index: number) => item)
        }
        .listDirection(Axis.Horizontal)
        .scrollBar(BarState.Off)
        .height(70)
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .borderRadius(12)
      .margin({ bottom: 12 })
    }
  }
}

@Component
export struct CheckoutAddressCard {
  @Prop address: Address;
  @Prop isSelected: boolean = false;
  onSelect: (address: Address) => void = () => {};

  build() {
    Row() {
      Radio({ value: this.address.id, group: 'address' })
        .checked(this.isSelected)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            this.onSelect(this.address);
          }
        })
        .margin({ right: 12 })

      Column() {
        Row() {
          Text(this.address.label)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.TEXT_PRIMARY)

          if (this.address.isDefault) {
            Text('Default')
              .fontSize(9)
              .fontColor(Color.White)
              .backgroundColor(AppConstants.SUCCESS_COLOR)
              .borderRadius(6)
              .padding({ left: 5, right: 5, top: 1, bottom: 1 })
              .margin({ left: 8 })
          }
        }

        Text(this.address.fullName)
          .fontSize(11)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 4 })

        Text(this.address.getFullAddress())
          .fontSize(10)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .maxLines(2)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.isSelected ? '#E3F2FD' : AppConstants.BACKGROUND_COLOR)
    .borderRadius(10)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onSelect(this.address);
    })
  }
}

@Component
export struct CheckoutPaymentOption {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop isSelected: boolean = false;
  onSelect: () => void = () => {};

  build() {
    Row() {
      Radio({ value: this.title, group: 'payment' })
        .checked(this.isSelected)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            this.onSelect();
          }
        })
        .margin({ right: 12 })

      Column() {
        Text(this.title)
          .fontSize(13)
          .fontColor(AppConstants.TEXT_PRIMARY)
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      this.onSelect();
    })
  }
}

@Component
export struct CheckoutSummaryRow {
  @Prop label: string = '';
  @Prop value: string = '';

  build() {
    Row() {
      Text(this.label)
        .fontSize(13)
        .fontColor(AppConstants.TEXT_SECONDARY)

      Blank()

      Text(this.value)
        .fontSize(13)
        .fontColor(this.value === 'FREE' ? AppConstants.SUCCESS_COLOR : AppConstants.TEXT_PRIMARY)
    }
    .width('100%')
    .margin({ bottom: 8 })
  }
}

@Component
export struct CheckoutPromoCodeRow {
  @Prop promoCode: string = '';
  onChange: (value: string) => void = () => {};
  onApply: () => void = () => {};

  build() {
    Column() {
      Text('Promo Code')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 8 })

      Row() {
        TextInput({ placeholder: 'Enter code', text: this.promoCode })
          .fontSize(12)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .placeholderColor(AppConstants.TEXT_SECONDARY)
          .backgroundColor(AppConstants.BACKGROUND_COLOR)
          .borderRadius(16)
          .height(36)
          .layoutWeight(1)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.onChange(value);
          })

        Button('Apply')
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor(AppConstants.PRIMARY_COLOR)
          .borderRadius(16)
          .height(36)
          .margin({ left: 8 })
          .onClick(() => {
            this.onApply();
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 12 })
  }
}

@Component
export struct CheckoutTrustBadge {
  @Prop label: string = '';

  build() {
    Column() {
      Image($r('app.media.icon_shield'))
        .width(20)
        .height(20)
        .fillColor(AppConstants.PRIMARY_COLOR)

      Text(this.label)
        .fontSize(9)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .width('30%')
    .padding(8)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(8)
  }
}

@Component
export struct CheckoutTrustBadgesRow {
  build() {
    Row() {
      CheckoutTrustBadge({ label: 'Safe Pay' })
      CheckoutTrustBadge({ label: 'Secure' })
      CheckoutTrustBadge({ label: 'Protection' })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: 12 })
  }
}
