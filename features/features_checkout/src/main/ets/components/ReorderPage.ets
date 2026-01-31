import { AppConstants, Cart, Order, OrderItem, getPastOrders, Product } from 'commons_lib';

@Component
export struct ReorderPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;

  @State pastOrders: Order[] = [];
  @State isLoading: boolean = true;

  aboutToAppear(): void {
    this.loadPastOrders();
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

  loadPastOrders(): void {
    setTimeout(() => {
      this.pastOrders = getPastOrders();
      this.isLoading = false;
    }, 500);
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

          Text('Reorder')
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

        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
            Text('Loading orders...')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.pastOrders.length === 0) {
          Column() {
            Image($r('app.media.icon_orders'))
              .width(64)
              .height(64)
              .fillColor(AppConstants.TEXT_SECONDARY)
              .margin({ bottom: 16 })

            Text('No past orders')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppConstants.TEXT_PRIMARY)

            Text('Make your first purchase to see orders here')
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
                this.pageInfos.clear();
                this.pageInfos.pushPathByName('Main', null);
              })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .padding(16)
        } else {
          Scroll() {
            Column() {
              Text('Your Past Orders')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')
                .margin({ bottom: 12 })

              ForEach(this.pastOrders, (order: Order) => {
                this.pastOrderCard(order);
              }, (item: string, index: number) => item)
            }
            .padding(12)
          }
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Off)
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppConstants.BACKGROUND_COLOR)
    }
    .hideTitleBar(true)
  }

  @Builder
  pastOrderCard(order: Order) {
    Column() {
      // Order header
      Row() {
        Column() {
          Text(`Order #${order.orderNumber}`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.TEXT_PRIMARY)

          Text(order.orderDate)
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text(`$${order.totalAmount.toFixed(2)}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)
      }
      .width('100%')
      .margin({ bottom: 12 })

      // Items preview
      Column() {
        ForEach(order.items.slice(0, 3), (item: OrderItem) => {
          Row() {
            Image(item.productImage)
              .width(44)
              .height(44)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)

            Column() {
              Text(item.productName)
                .fontSize(12)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row() {
                Text(`Qty: ${item.quantity.toString()}`)
                  .fontSize(10)
                  .fontColor(AppConstants.TEXT_SECONDARY)

                Text(' | ')
                  .fontSize(10)
                  .fontColor(AppConstants.TEXT_SECONDARY)

                Text(`$${item.price.toFixed(2)}`)
                  .fontSize(10)
                  .fontColor(AppConstants.TEXT_SECONDARY)
              }
              .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .margin({ left: 10 })

            // Quick add button for individual item
            Button() {
              Text('+')
                .fontSize(14)
                .fontColor(Color.White)
            }
            .width(28)
            .height(28)
            .backgroundColor(AppConstants.PRIMARY_COLOR)
            .borderRadius(14)
            .onClick(() => {
              this.addItemToCart(item);
            })
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })
        }, (item: string, index: number) => item)

        if (order.items.length > 3) {
          Text('+ ' + (order.items.length - 3).toString() + ' more items')
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 4 })
        }
      }

      Divider()
        .margin({ top: 12, bottom: 12 })

      // Reorder button
      Button('Reorder All Items')
        .width('100%')
        .height(40)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .backgroundColor(AppConstants.PRIMARY_COLOR)
        .borderRadius(20)
        .onClick(() => {
          this.reorderAll(order);
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 12 })
  }

  addItemToCart(item: OrderItem): void {
    const product = new Product(
      item.productId,
      item.productName,
      item.price,
      item.price,
      item.productImage,
      0,
      '0',
      10,
      '',
      ''
    );
    this.cart.addItem(product, item.quantity);
      this.showToast(`Added ${item.productName} to cart`);
    }

  reorderAll(order: Order): void {
    order.items.forEach((item: OrderItem) => {
      const product = new Product(
        item.productId,
        item.productName,
        item.price,
        item.price,
        item.productImage,
        0,
        '0',
        10,
        '',
        ''
      );
      this.cart.addItem(product, item.quantity);
    });

      this.showToast(`Added ${order.items.length} items to cart`);

    // Navigate to cart
    setTimeout(() => {
      this.pageInfos.pop();
    }, 500);
  }
}

