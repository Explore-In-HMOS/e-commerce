import { AppConstants } from 'commons_lib';

@Component
export struct SettingsPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @State orderAlerts: boolean = true;
  @State dealAlerts: boolean = false;
  @State pushNotifications: boolean = true;
  @State darkMode: boolean = true;

  private versionText: string = '1.0.0';
  private rowH: number = 44;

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

          Text('Settings')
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

        Scroll() {
          Column() {
            // Notifications Section
            Text('Notifications')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            Column() {
              this.toggleRow('Order Alerts', 'Get notified about order updates', this.orderAlerts,
                (v: boolean) => this.orderAlerts = v);
              this.toggleRow('Deal Alerts', 'Get notified about flash sales', this.dealAlerts,
                (v: boolean) => this.dealAlerts = v);
              this.toggleRow('Push Notifications', 'Receive push notifications', this.pushNotifications,
                (v: boolean) => this.pushNotifications = v);
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 16 })

            // Appearance Section
            Text('Appearance')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            Column() {
              this.toggleRow('Dark Mode', 'Use dark theme', this.darkMode,
                (v: boolean) => this.darkMode = v);
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 16 })

            // Connection Section
            Text('Connection')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            Column() {
              this.connectivityRow('Phone Connection', true);
              this.connectivityRow('Internet', true);
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 16 })

            // About Section
            Text('About')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            Column() {
              this.infoRow('Version', this.versionText);
              this.infoRow('Build', '2024.01.21');
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
          }
          .padding(12)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppConstants.BACKGROUND_COLOR)
    }
    .hideTitleBar(true)
  }

  @Builder
  private toggleRow(label: string, description: string, value: boolean, onChange: (v: boolean) => void) {
    Row() {
      Column() {
        Text(label)
          .fontSize(14)
          .fontColor(AppConstants.TEXT_PRIMARY)

        Text(description)
          .fontSize(11)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .onChange((isOn: boolean) => onChange(isOn))
        .selectedColor(AppConstants.PRIMARY_COLOR)
        .switchPointColor(Color.White)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  @Builder
  private connectivityRow(label: string, connected: boolean) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .layoutWeight(1)

      Row() {
        Circle()
          .width(8)
          .height(8)
          .fill(connected ? AppConstants.SUCCESS_COLOR : AppConstants.TEXT_SECONDARY)
          .margin({ right: 6 })

        Text(connected ? 'Connected' : 'Disconnected')
          .fontSize(12)
          .fontColor(connected ? AppConstants.SUCCESS_COLOR : AppConstants.TEXT_SECONDARY)
      }
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
  }

  @Builder
  private infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .layoutWeight(1)

      Text(value)
        .fontSize(12)
        .fontColor(AppConstants.TEXT_SECONDARY)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
  }
}
