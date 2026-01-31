import { AppConstants, Cart, CartItem, Address, AddressManager, MobileConnectionService, ConnectionStatus, OrderManager, OrderItem } from 'commons_lib';
import {
  CheckoutItemsPreview,
  CheckoutPaymentOption,
  CheckoutSummaryRow,
  CheckoutPromoCodeRow,
  CheckoutTrustBadgesRow
} from './CheckoutPageWidgets';
import { CheckoutAddressSelector } from './CheckoutAddressSelector';

@Component
export struct CheckoutPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;

  @State selectedPayment: number = 0;
  @State isProcessing: boolean = false;
  @State promoCode: string = '';
  @State discountAmount: number = 0;
  @State freeShippingOverride: boolean = false;
  @State showAddressSelector: boolean = false;
  @State addresses: Address[] = [];
  @State selectedAddress: Address | null = null;
  @State isPhoneConnected: boolean = false;

  private addressManager: AddressManager = AddressManager.getInstance();
  private connectionService: MobileConnectionService = MobileConnectionService.getInstance();
  private orderManager: OrderManager = OrderManager.getInstance();

  aboutToAppear(): void {
    this.addresses = this.addressManager.getAddresses();
    this.selectedAddress = this.addressManager.getSelectedAddress();
    this.isPhoneConnected = this.connectionService.isConnected();
  }

  private showToast(message: string): void {
    try {
      const prompt = this.getUIContext()?.getPromptAction();
      if (prompt) {
        prompt.showToast({ message });
      }
    } catch (error) {
      console.warn('Toast failed', error);
    }
  }

  build() {
    NavDestination() {
      Column() {
        // Header
        Row() {
          Button() {
            Image($r('app.media.icon_back'))
              .width(20)
              .height(20)
              .fillColor(AppConstants.TEXT_PRIMARY)
          }
          .width(36)
          .height(36)
          .backgroundColor('transparent')
          .onClick(() => {
            this.pageInfos.pop();
          })

          Text('Checkout')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Column().width(36)
        }
        .width('100%')
        .height(48)
        .padding({ left: 8, right: 8 })
        .backgroundColor(AppConstants.SURFACE_COLOR)

        // Connection status warning
        if (!this.isPhoneConnected) {
          Row() {
            Circle()
              .width(8)
              .height(8)
              .fill('#F39C12')
            Text('Offline mode - Order will sync when connected')
              .fontSize(11)
              .fontColor('#F39C12')
              .margin({ left: 8 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .backgroundColor('#FFF3E0')
        }

        Scroll() {
          Column() {
            // Items preview
            CheckoutItemsPreview({ cart: this.cart })

            // Delivery Address
            Column() {
              Row() {
                Text('Delivery Address')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppConstants.TEXT_PRIMARY)

                Blank()

                Text('Change')
                  .fontSize(12)
                  .fontColor(AppConstants.PRIMARY_COLOR)
                  .onClick(() => {
                    this.showAddressSelector = true;
                  })
              }
              .width('100%')
              .margin({ bottom: 12 })

              if (this.selectedAddress) {
                Row() {
                  Column() {
                    Row() {
                      Text(this.selectedAddress.label)
                        .fontSize(10)
                        .fontColor(Color.White)
                        .backgroundColor(AppConstants.PRIMARY_COLOR)
                        .borderRadius(8)
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })

                      if (this.selectedAddress.isDefault) {
                        Text('Default')
                          .fontSize(9)
                          .fontColor(AppConstants.SUCCESS_COLOR)
                          .margin({ left: 6 })
                      }
                    }
                    .margin({ bottom: 6 })

                    Text(this.selectedAddress.fullName)
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppConstants.TEXT_PRIMARY)
                    Text(this.selectedAddress.street)
                      .fontSize(12)
                      .fontColor(AppConstants.TEXT_SECONDARY)
                      .margin({ top: 2 })
                    Text(`${this.selectedAddress.city}, ${this.selectedAddress.state} ${this.selectedAddress.zipCode}`)
                      .fontSize(12)
                      .fontColor(AppConstants.TEXT_SECONDARY)
                    Text(this.selectedAddress.phone)
                      .fontSize(12)
                      .fontColor(AppConstants.TEXT_SECONDARY)
                      .margin({ top: 4 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Image($r('app.media.icon_chevron_right'))
                    .width(16)
                    .height(16)
                    .fillColor(AppConstants.TEXT_SECONDARY)
                }
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 12 })
            .onClick(() => {
              this.showAddressSelector = true;
            })

            // Promo Code
            CheckoutPromoCodeRow({
              promoCode: this.promoCode,
              onChange: (value: string) => {
                this.promoCode = value;
              },
              onApply: () => {
                this.applyPromoCode();
              }
            })

            // Payment Method
            Column() {
              Text('Payment Method')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')
                .margin({ bottom: 12 })

              CheckoutPaymentOption({
                title: 'Credit Card',
                subtitle: '**** 4242',
                isSelected: this.selectedPayment === 0,
                onSelect: () => {
                  this.selectedPayment = 0;
                }
              })
              CheckoutPaymentOption({
                title: 'PayPal',
                subtitle: 'john@example.com',
                isSelected: this.selectedPayment === 1,
                onSelect: () => {
                  this.selectedPayment = 1;
                }
              })
              CheckoutPaymentOption({
                title: 'Apple Pay',
                subtitle: '',
                isSelected: this.selectedPayment === 2,
                onSelect: () => {
                  this.selectedPayment = 2;
                }
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 12 })

            // Trust badges
            CheckoutTrustBadgesRow()

            // Order Summary
            Column() {
              Text('Order Summary')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')
                .margin({ bottom: 12 })

              CheckoutSummaryRow({ label: 'Subtotal', value: `$${this.cart.getTotalPrice().toFixed(2)}` })
              CheckoutSummaryRow({ label: 'Shipping', value: this.getShippingLabel() })
              CheckoutSummaryRow({ label: 'Tax (8%)', value: `$${(this.cart.getTotalPrice() * 0.08).toFixed(2)}` })
              if (this.discountAmount > 0) {
                CheckoutSummaryRow({ label: 'Discount', value: `-$${this.discountAmount.toFixed(2)}` })
              }

              Divider().margin({ top: 8, bottom: 8 })

              Row() {
                Text('Total')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.TEXT_PRIMARY)

                Blank()

                Text(`$${this.calculateTotal().toFixed(2)}`)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.PRIMARY_COLOR)
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
          }
          .padding(12)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // Place Order Button
        Column() {
          Button(this.isProcessing ? 'Processing...' : 'Place Order')
            .width('100%')
            .height(40)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .backgroundColor(this.isProcessing ? AppConstants.TEXT_SECONDARY : AppConstants.PRIMARY_COLOR)
            .borderRadius(20)
            .enabled(!this.isProcessing)
            .onClick(() => {
              this.processOrder();
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor(AppConstants.SURFACE_COLOR)
        .shadow({ radius: 8, color: '#20000000', offsetY: -2 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppConstants.BACKGROUND_COLOR)

      // Address Selector Overlay
      if (this.showAddressSelector) {
        CheckoutAddressSelector({
          addresses: this.addresses,
          selectedAddressId: this.selectedAddress?.id ?? '',
          onSelect: (selected: Address) => {
            this.addressManager.selectAddress(selected.id);
            this.selectedAddress = selected;
            this.showAddressSelector = false;
          },
          onClose: () => {
            this.showAddressSelector = false;
          }
        })
      }
    }
    .hideTitleBar(true)
  }

  calculateTotal(): number {
    const subtotal = this.cart.getTotalPrice();
    const shipping = this.getShippingCost(subtotal);
    const tax = subtotal * 0.08;
    return Math.max(0, subtotal + shipping + tax - this.discountAmount);
  }

  getShippingCost(subtotal: number): number {
    if (this.freeShippingOverride) {
      return 0;
    }
    return subtotal >= 20 ? 0 : 4.99;
  }

  getShippingLabel(): string {
    return this.getShippingCost(this.cart.getTotalPrice()) === 0 ? 'FREE' : '$4.99';
  }

  applyPromoCode(): void {
    const code = this.promoCode.trim().toUpperCase();
    const subtotal = this.cart.getTotalPrice();
    this.discountAmount = 0;
    this.freeShippingOverride = false;

    if (code === 'SAVE10') {
      this.discountAmount = Math.min(subtotal * 0.1, 20);
    } else if (code === 'FREESHIP') {
      this.freeShippingOverride = true;
    }
  }

  processOrder(): void {
    this.isProcessing = true;

    // Sync with phone if connected
    if (this.connectionService.isConnected()) {
      this.connectionService.syncNow().then((synced: boolean) => {
        this.completeOrder(synced ? 'Order placed and synced!' : 'Order placed (sync pending)');
      });
    } else {
      // Offline mode - order will be synced later
      setTimeout(() => {
        this.completeOrder('Order saved - will sync when connected');
      }, 1500);
    }
  }

  private completeOrder(message: string): void {
    // Create order items from cart
    const orderItems: OrderItem[] = this.cart.items.map((cartItem: CartItem) => {
      return new OrderItem(
        cartItem.product.id,
        cartItem.product.name,
        cartItem.product.image,
        cartItem.quantity,
        cartItem.product.price
      );
    });

    // Get shipping address
    const shippingAddress = this.selectedAddress ?
      this.selectedAddress.getFullAddress() :
      'No address selected';

    // Create the order
    const order = this.orderManager.createOrder(
      orderItems,
      this.calculateTotal(),
      shippingAddress
    );

    this.isProcessing = false;
    this.cart.clear();
    this.showToast(`${message} - ${order.orderNumber}`);
    this.pageInfos.pop();
    console.info(`Order ${order.orderNumber} placed successfully!`);
  }
}

