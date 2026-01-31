import { AppConstants } from 'commons_lib';

// Interface for notification content
export interface NotificationContent {
  title: string;
  message: string;
}

@Component
export struct OrderNotification {
  @Prop title: string = 'Order Shipped!';
  @Prop message: string = 'Your order is out for delivery';
  @Prop timeText: string = 'Just now';
  @State ringScale: number = 0.75;
  @State ringOpacity: number = 0.0;
  @State cardGlow: number = 0.10;
  @State isVisible: boolean = true;

  private timerId: number = -1;
  private uiContext: UIContext | undefined = undefined;
  onDismiss: () => void = () => {};

  aboutToAppear(): void {
    this.uiContext = this.getUIContext();
    if (!this.uiContext) {
      console.warn('OrderNotification: no uiContext');
      return;
    }
    this.startPulseLoop();
  }

  aboutToDisappear(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private startPulseLoop() {
    this.ringScale = 0.75;
    this.ringOpacity = 0.0;
    this.playPulseOnce();
    this.timerId = setInterval(() => {
      this.playPulseOnce();
    }, 900);
  }

  private playPulseOnce() {
    this.uiContext?.animateTo({
      duration: 80,
      curve: Curve.EaseOut
    }, () => {
      this.ringOpacity = 0.85;
      this.ringScale = 0.85;
      this.cardGlow = 0.16;
    });

    setTimeout(() => {
      this.uiContext?.animateTo({
        duration: 520,
        curve: Curve.EaseInOut
      }, () => {
        this.ringScale = 1.45;
        this.ringOpacity = 0.0;
        this.cardGlow = 0.10;
      });
    }, 90);
  }

  build() {
    if (this.isVisible) {
      Stack() {
        // Dark overlay
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.7)')
          .onClick(() => {
            this.dismiss();
          })

        Stack() {
          // Pulse ring
          Circle()
            .width(200)
            .height(200)
            .stroke(AppConstants.PRIMARY_COLOR)
            .strokeWidth(2)
            .fill(Color.Transparent)
            .opacity(this.ringOpacity)
            .scale({ x: this.ringScale, y: this.ringScale })

          // Notification card
          Column() {
            // Icon
            Column() {
              Image($r('app.media.icon_notification'))
                .width(28)
                .height(28)
                .fillColor(AppConstants.PRIMARY_COLOR)
            }
            .width(56)
            .height(56)
            .borderRadius(28)
            .backgroundColor('#FFE7C1')
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 12 })

            // Title
            Text(this.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .margin({ bottom: 8 })

            // Message
            Text(this.message)
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .textAlign(TextAlign.Center)
              .width('90%')
              .margin({ bottom: 12 })

            // Time
            Text(this.timeText)
              .fontSize(10)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .margin({ bottom: 16 })

            // Action buttons
            Row() {
              Button('View Order')
                .fontSize(12)
                .fontColor(Color.White)
                .backgroundColor(AppConstants.PRIMARY_COLOR)
                .borderRadius(16)
                .height(32)
                .layoutWeight(1)
                .onClick(() => {
                  this.dismiss();
                })

              Button('Dismiss')
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .backgroundColor(AppConstants.SURFACE_COLOR)
                .borderRadius(16)
                .height(32)
                .layoutWeight(1)
                .margin({ left: 8 })
                .onClick(() => {
                  this.dismiss();
                })
            }
            .width('100%')
          }
          .width('85%')
          .padding(20)
          .borderRadius(20)
          .border({ width: 1, color: 'rgba(255,255,255,0.2)' })
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .shadow({ radius: 16, offsetX: 0, offsetY: 4, color: 'rgba(0,0,0,0.3)' })

          // Glow effect
          Column()
            .width('85%')
            .height(180)
            .borderRadius(20)
            .backgroundColor(Color.White)
            .opacity(this.cardGlow)
            .blendMode(BlendMode.SRC_OVER)
        }
        .alignContent(Alignment.Center)
      }
      .width('100%')
      .height('100%')
    }
  }

  private dismiss() {
    this.isVisible = false;
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
    this.onDismiss();
  }
}

// Notification types for different order statuses
export enum OrderNotificationType {
  shipped = 'shipped',
  outForDelivery = 'out_for_delivery',
  delivered = 'delivered',
  processing = 'processing'
}

export function getNotificationContent(type: OrderNotificationType, productName: string): NotificationContent {
  const shippedContent: NotificationContent = {
    title: 'Order Shipped!',
    message: `Your ${productName} has been shipped and is on the way`
  };
  const outForDeliveryContent: NotificationContent = {
    title: 'Out for Delivery!',
    message: `Your ${productName} is out for delivery today`
  };
  const deliveredContent: NotificationContent = {
    title: 'Order Delivered!',
    message: `Your ${productName} has been delivered`
  };
  const processingContent: NotificationContent = {
    title: 'Order Confirmed!',
    message: `Your ${productName} is being processed`
  };
  const defaultContent: NotificationContent = {
    title: 'Order Update',
    message: `Update for your ${productName}`
  };

  switch (type) {
    case OrderNotificationType.shipped:
      return shippedContent;
    case OrderNotificationType.outForDelivery:
      return outForDeliveryContent;
    case OrderNotificationType.delivered:
      return deliveredContent;
    case OrderNotificationType.processing:
      return processingContent;
    default:
      return defaultContent;
  }
}
