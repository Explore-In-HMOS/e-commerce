import { ConnectionInfo, MobileConnectionService } from 'commons_lib';

@Component
export struct MainConnectionCard {
  @Prop connectionInfo: ConnectionInfo | null = null;
  @Prop isConnecting: boolean = false;
  onSync: () => void = () => {};
  onConnect: () => void = () => {};

  private connectionService: MobileConnectionService = MobileConnectionService.getInstance();

  build() {
    Column() {
      Row() {
        Column() {
          Row() {
            Circle().width(10).height(10).fill(this.connectionService.getStatusColor())
            Text(this.connectionInfo?.deviceName ?? 'No Device')
              .fontSize(12).fontWeight(FontWeight.Medium).fontColor(Color.White).margin({ left: 8 })
          }
          Text(this.connectionService.getStatusText()).fontSize(10).fontColor('#888888').margin({ top: 4 })
          if (this.connectionInfo && this.connectionService.isConnected()) {
            Text(`Last sync: ${this.connectionInfo.lastSyncTime}`)
              .fontSize(9).fontColor('#666666').margin({ top: 2 })
          }
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)

        if (this.connectionService.isConnected()) {
          Button('Sync')
            .fontSize(11).fontColor('#0D0D0D').backgroundColor('#4ECDC4')
            .borderRadius(12).height(28)
            .onClick(() => { this.onSync(); })
        } else {
          Button(this.isConnecting ? '...' : 'Connect')
            .fontSize(11).fontColor(Color.White).backgroundColor('#3498DB')
            .borderRadius(12).height(28).enabled(!this.isConnecting)
            .onClick(() => { this.onConnect(); })
        }
      }.width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ top: 8 })
  }
}
