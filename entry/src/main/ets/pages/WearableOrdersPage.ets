import { MobileConnectionService, Order, OrderManager } from 'commons_lib';

// Wearable Orders Page
@Component
export struct WearableOrdersPage {
  onBack: () => void = () => {
  };

  onOrderTap: (order: Order) => void = () => {
  };

  @State lastSyncTime: string = '';
  @State isConnected: boolean = false;
  @State orders: Order[] = [];
  private connectionService: MobileConnectionService = MobileConnectionService.getInstance();
  private orderManager: OrderManager = OrderManager.getInstance();

  aboutToAppear(): void {
    this.isConnected = this.connectionService.isConnected();
    const info = this.connectionService.getConnectionInfo();
    this.lastSyncTime = info.lastSyncTime || 'Never';
    this.orders = this.orderManager.getOrders();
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

      this.wearableHeader('Orders');

      // Sync status
      Row() {
        Circle()
          .width(6)
          .height(6)
          .fill(this.isConnected ? '#4ECDC4' : '#666666')
        Text(this.isConnected ? `Synced: ${this.lastSyncTime}` : 'Offline')
          .fontSize(10)
          .fontColor('#666666')
          .margin({ left: 6 })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })
      .justifyContent(FlexAlign.End)

      Scroll() {
        Column() {
          if (this.orders.length === 0) {
            Column() {
              Text('No orders yet')
                .fontSize(14)
                .fontColor('#666666')
              Text('Your orders will appear here')
                .fontSize(11)
                .fontColor('#444444')
                .margin({ top: 4 })
            }
            .width('100%')
            .height(150)
            .justifyContent(FlexAlign.Center)
          } else {
            ForEach(this.orders, (order: Order) => {
              this.orderItemCard(order);
            }, (order: Order) => order.id)
          }
        }
        .padding(8)
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D0D0D')
  }

  @Builder
  orderItemCard(order: Order) {
    Column() {
      Row() {
        Text(order.orderNumber)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)

        Text(order.status)
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor(order.getStatusColor())
          .borderRadius(8)
          .padding({
            left: 8,
            right: 8,
            top: 3,
            bottom: 3
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Row() {
        Column() {
          Text(`$${order.totalAmount.toFixed(2)}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4ECDC4')
          Text(`${order.getItemCount()} items`)
            .fontSize(10)
            .fontColor('#666666')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(order.orderDate)
            .fontSize(10)
            .fontColor('#666666')
          Text('View >')
            .fontSize(11)
            .fontColor('#4ECDC4')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onOrderTap(order);
    })
  }
}
