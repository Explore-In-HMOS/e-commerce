import { AppConstants } from 'commons_lib';

@Component
export struct IndexAccountPage {
  @State isLoggedIn: boolean = false;

  build() {
    Column() {
      Text('Account')
        .fontSize(18).fontWeight(FontWeight.Bold).fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%').padding(12)

      Scroll() {
        Column() {
          Row() {
            Image($r('app.media.icon_account'))
              .width(48).height(48).borderRadius(24).backgroundColor(AppConstants.PRIMARY_COLOR)

            Column() {
              Text(this.isLoggedIn ? 'John Doe' : 'Guest User')
                .fontSize(16).fontWeight(FontWeight.Medium).fontColor(AppConstants.TEXT_PRIMARY)
              Text(this.isLoggedIn ? 'john@example.com' : 'Sign in to sync your data')
                .fontSize(12).fontColor(AppConstants.TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })
          }
          .width('100%').padding(12).backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12).margin({ bottom: 12 })

          this.menuItem('My Orders', $r('app.media.icon_orders'));
          this.menuItem('Wishlist', $r('app.media.icon_favorites'));
          this.menuItem('Addresses', $r('app.media.icon_address'));
          this.menuItem('Settings', $r('app.media.icon_settings'));
          this.menuItem('Help', $r('app.media.icon_help'));

          Button(this.isLoggedIn ? 'Sign Out' : 'Sign In')
            .width('100%').height(40).fontSize(14).borderRadius(20).margin({ top: 12 })
            .backgroundColor(this.isLoggedIn ? AppConstants.SURFACE_COLOR : AppConstants.PRIMARY_COLOR)
            .fontColor(this.isLoggedIn ? AppConstants.TEXT_PRIMARY : Color.White)
            .onClick(() => { this.isLoggedIn = !this.isLoggedIn; })
        }.padding(8)
      }
      .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)
    }
    .width('100%').height('100%')
  }

  @Builder
  menuItem(title: string, icon: Resource) {
    Row() {
      Image(icon).width(20).height(20).fillColor(AppConstants.TEXT_PRIMARY)
      Text(title).fontSize(14).fontColor(AppConstants.TEXT_PRIMARY).layoutWeight(1).margin({ left: 12 })
      Image($r('app.media.icon_chevron_right')).width(16).height(16).fillColor(AppConstants.TEXT_SECONDARY)
    }
    .width('100%').padding(12).backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12).margin({ bottom: 8 })
  }
}
