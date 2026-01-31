import { AppConstants, Address } from 'commons_lib';
import { CheckoutAddressCard } from './CheckoutPageWidgets';

@Component
export struct CheckoutAddressSelector {
  @Prop addresses: Address[] = [];
  @Prop selectedAddressId: string = '';
  onSelect: (address: Address) => void = () => {};
  onClose: () => void = () => {};

  build() {
    Column() {
      Column() {
        Row() {
          Text('Select Address')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)

          Blank()

          Button() {
            Text('X')
              .fontSize(14)
              .fontColor(AppConstants.TEXT_SECONDARY)
          }
          .width(28)
          .height(28)
          .backgroundColor(AppConstants.BACKGROUND_COLOR)
          .borderRadius(14)
          .onClick(() => {
            this.onClose();
          })
        }
        .width('100%')
        .margin({ bottom: 16 })

        ForEach(this.addresses, (address: Address) => {
          CheckoutAddressCard({
            address: address,
            isSelected: this.selectedAddressId === address.id,
            onSelect: (selected: Address) => {
              this.onSelect(selected);
            }
          })
        }, (item: string, index: number) => item)
      }
      .width('90%')
      .padding(16)
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.7)')
    .justifyContent(FlexAlign.Center)
  }
}
