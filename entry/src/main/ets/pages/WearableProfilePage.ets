import { MobileConnectionService } from 'commons_lib';

// Wearable Profile Page
@Component
export struct WearableProfilePage {
  onBack: () => void = () => {
  };

  @State isLoggedIn: boolean = false;
  @State isConnected: boolean = false;
  @State deviceName: string = '';
  @State batteryLevel: number = 0;
  private connectionService: MobileConnectionService = MobileConnectionService.getInstance();

  aboutToAppear(): void {
    this.isConnected = this.connectionService.isConnected();
    const info = this.connectionService.getConnectionInfo();
    this.deviceName = info.deviceName || 'No Device';
    this.batteryLevel = info.batteryLevel;
  }

  build() {
    Column() {
      Row() {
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

        Text('Account')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Column().width(36)
      }
      .width('100%')
      .height(48)
      .padding({ left: 8, right: 8 })

      Scroll() {
        Column() {
          Column() {
            Column() {
              Text(this.isLoggedIn ? 'J' : '?')
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
            }
            .width(70)
            .height(70)
            .borderRadius(35)
            .backgroundColor('#3498DB')
            .justifyContent(FlexAlign.Center)

            Text(this.isLoggedIn ? 'John Doe' : 'Guest')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 12 })

            Text(this.isLoggedIn ? 'john@email.com' : 'Sign in for more')
              .fontSize(11)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .width('100%')
          .padding(16)
          .alignItems(HorizontalAlign.Center)

          // Connected device card
          Column() {
            Row() {
              Column() {
                Text('Connected Device')
                  .fontSize(12)
                  .fontColor('#888888')
                Row() {
                  Circle()
                    .width(8)
                    .height(8)
                    .fill(this.isConnected ? '#4ECDC4' : '#666666')
                  Text(this.isConnected ? this.deviceName : 'Not Connected')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Color.White)
                    .margin({ left: 8 })
                }
                .margin({ top: 6 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              if (this.isConnected) {
                Column() {
                  Row() {
                    Text('🔋')
                      .fontSize(12)
                    Text(`${this.batteryLevel}%`)
                      .fontSize(12)
                      .fontColor(this.batteryLevel > 20 ? '#4ECDC4' : '#E74C3C')
                      .margin({ left: 4 })
                  }
                }.backgroundColor(Color.Transparent)
              }
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#1A1A2E')
          .borderRadius(12)
          .margin({ bottom: 12 })

          this.profileMenuItem('Addresses');
          this.profileMenuItem('Payment');
          this.profileMenuItem('Settings');
          this.profileMenuItem('Help');

          Button(this.isLoggedIn ? 'Sign Out' : 'Sign In')
            .width('100%')
            .height(44)
            .fontSize(14)
            .backgroundColor(this.isLoggedIn ? '#E74C3C' : '#4ECDC4')
            .fontColor(this.isLoggedIn ? Color.White : '#0D0D0D')
            .borderRadius(22)
            .margin({ top: 16 })
            .onClick(() => {
              this.isLoggedIn = !this.isLoggedIn;
            })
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
  profileMenuItem(title: string) {
    Row() {
      Text(title)
        .fontSize(13)
        .fontColor(Color.White)
        .layoutWeight(1)

      Text('>')
        .fontSize(14)
        .fontColor('#666666')
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ bottom: 8 })
  }
}
