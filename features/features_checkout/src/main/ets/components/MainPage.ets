import { AppConstants, Cart } from 'commons_lib';
import {
  AddressInfo,
  PaymentMethod,
  CheckoutOrderSummaryStep,
  CheckoutAddressStep,
  CheckoutPaymentStep,
  CheckoutProcessingView,
  CheckoutOrderSuccessView
} from './CheckoutMainSteps';

@Component
export struct MainPage {
  @Link cart: Cart;
  @State currentStep: number = 0;
  @State selectedAddress: number = 0;
  @State selectedPayment: number = 0;
  @State isProcessing: boolean = false;
  @State orderPlaced: boolean = false;
  @State orderId: string = '';
  onBack: () => void = () => {};
  onOrderComplete: () => void = () => {};

  private addresses: AddressInfo[] = [];
  private paymentMethods: PaymentMethod[] = [];

  aboutToAppear(): void {
    this.addresses = [
      { id: 0, label: 'Home', address: '123 Main Street, City' } as AddressInfo,
      { id: 1, label: 'Work', address: '456 Office Blvd, Town' } as AddressInfo
    ];

    this.paymentMethods = [
      { id: 0, label: 'Visa', icon: $r('app.media.icon_card'), lastFour: '4242' } as PaymentMethod,
      { id: 1, label: 'Mastercard', icon: $r('app.media.icon_card'), lastFour: '8888' } as PaymentMethod,
      { id: 2, label: 'Huawei Pay', icon: $r('app.media.icon_card'), lastFour: '' } as PaymentMethod
    ];
  }

  build() {
    Column() {
      if (this.orderPlaced) {
        CheckoutOrderSuccessView({
          orderId: this.orderId,
          onContinue: () => {
            this.cart.clear();
            this.onOrderComplete();
          }
        })
      } else if (this.isProcessing) {
        CheckoutProcessingView()
      } else {
        Column() {
          Row() {
            Button() {
              Image($r('app.media.icon_back'))
                .width(20)
                .height(20)
                .fillColor(AppConstants.TEXT_PRIMARY)
            }
            .width(32)
            .height(32)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              if (this.currentStep > 0) {
                this.currentStep--;
              } else {
                this.onBack();
              }
            })

            Text(this.getStepTitle())
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)

            Column().width(32)
          }
          .width('100%')
          .padding(8)

          Row() {
            ForEach([0, 1, 2], (step: number) => {
              Circle()
                .width(8)
                .height(8)
                .fill(this.currentStep >= step ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)
                .margin({ right: step < 2 ? 8 : 0 })
            }, (item: string, index: number) => item)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 8 })

          Scroll() {
            Column() {
              if (this.currentStep === 0) {
                CheckoutOrderSummaryStep({ cart: this.cart })
              } else if (this.currentStep === 1) {
                CheckoutAddressStep({
                  addresses: this.addresses,
                  selectedAddress: this.selectedAddress,
                  onSelect: (id: number) => {
                    this.selectedAddress = id;
                  }
                })
              } else {
                CheckoutPaymentStep({
                  paymentMethods: this.paymentMethods,
                  selectedPayment: this.selectedPayment,
                  onSelect: (id: number) => {
                    this.selectedPayment = id;
                  }
                })
              }
            }
            .padding(8)
          }
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Off)
          .layoutWeight(1)

          Column() {
            if (this.currentStep < 2) {
              Button('Continue')
                .width('100%')
                .height(40)
                .fontSize(14)
                .backgroundColor(AppConstants.PRIMARY_COLOR)
                .fontColor(Color.White)
                .borderRadius(20)
                .onClick(() => {
                  this.currentStep++;
                })
            } else {
              Column() {
                Row() {
                  Text('Total:')
                    .fontSize(14)
                    .fontColor(AppConstants.TEXT_SECONDARY)

                  Text(`$${this.cart.getTotalPrice().toFixed(2)}`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppConstants.TEXT_PRIMARY)
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .margin({ bottom: 8 })

                Button('Pay Now')
                  .width('100%')
                  .height(44)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .backgroundColor(AppConstants.PRIMARY_COLOR)
                  .fontColor(Color.White)
                  .borderRadius(22)
                  .onClick(() => {
                    this.processPayment();
                  })
              }
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor(AppConstants.SURFACE_COLOR)
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  getStepTitle(): string {
    if (this.currentStep === 0) {
      return 'Review Order';
    } else if (this.currentStep === 1) {
      return 'Delivery';
    } else if (this.currentStep === 2) {
      return 'Payment';
    }
    return 'Checkout';
  }

  processPayment(): void {
    this.isProcessing = true;
    setTimeout(() => {
      this.isProcessing = false;
      this.orderPlaced = true;
      this.orderId = `ORD-${Date.now().toString().slice(-8)}`;
    }, 2000);
  }
}
