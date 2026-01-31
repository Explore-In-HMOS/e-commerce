import { AppConstants, Order, getActiveOrders, getPastOrders } from 'commons_lib';
import { OrderCard } from './OrderCard';
import { OrderDetailPage } from './OrderDetailPage';
import { TrackingTimelinePage } from './TrackingTimelinePage';
import { OrderTabButton, OrderEmptyState } from './OrderListWidgets';

@Component
export struct MainPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @State activeOrders: Order[] = [];
  @State pastOrders: Order[] = [];
  @State selectedTab: number = 0;
  @Provide selectedOrder: Order | null = null;
  @State showOrderDetail: boolean = false;
  @State showTracking: boolean = false;

  aboutToAppear(): void {
    this.loadOrders();
  }

  loadOrders(): void {
    this.activeOrders = getActiveOrders();
    this.pastOrders = getPastOrders();
  }

  build() {
    Column() {
      if (this.showTracking && this.selectedOrder) {
        TrackingTimelinePage({
          order: this.selectedOrder,
          onBack: () => {
            this.showTracking = false;
          }
        })
      } else if (this.showOrderDetail && this.selectedOrder) {
        OrderDetailPage({
          order: this.selectedOrder,
          onBack: () => {
            this.showOrderDetail = false;
            this.selectedOrder = null;
          },
          onTrack: () => {
            this.showTracking = true;
          }
        })
      } else {
        Column() {
          Text('My Orders')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .width('100%')
            .padding(12)

          Row() {
            OrderTabButton({
              label: 'Active',
              count: this.activeOrders.length,
              isSelected: this.selectedTab === 0,
              onSelect: () => {
                this.selectedTab = 0;
              }
            })
            OrderTabButton({
              label: 'Past',
              count: this.pastOrders.length,
              isSelected: this.selectedTab === 1,
              onSelect: () => {
                this.selectedTab = 1;
              }
            })
          }
          .width('100%')
          .padding({ left: 8, right: 8 })
          .justifyContent(FlexAlign.SpaceAround)

          Scroll() {
            Column() {
              if (this.selectedTab === 0) {
                if (this.activeOrders.length === 0) {
                  OrderEmptyState({ message: 'No active orders' })
                } else {
                  ForEach(this.activeOrders, (order: Order) => {
                    OrderCard({
                      order: order,
                      onTap: () => {
                        this.selectedOrder = order;
                        this.showOrderDetail = true;
                      }
                    })
                  }, (item: string, index: number) => item)
                }
              } else {
                if (this.pastOrders.length === 0) {
                  OrderEmptyState({ message: 'No past orders' })
                } else {
                  ForEach(this.pastOrders, (order: Order) => {
                    OrderCard({
                      order: order,
                      onTap: () => {
                        this.selectedOrder = order;
                        this.showOrderDetail = true;
                      }
                    })
                  }, (item: string, index: number) => item)
                }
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
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }
}
