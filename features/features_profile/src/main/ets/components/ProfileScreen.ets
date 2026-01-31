import { AppConstants } from 'commons_lib';

@Component
export struct ProfileScreen {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @State isLoggedIn: boolean = false;
  @State userName: string = 'Guest User';
  @State userEmail: string = '';

  build() {
    Column() {
      // Header
      Row() {
        Text('Account')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .justifyContent(FlexAlign.Center)

      Scroll() {
        Column() {
          // Profile card
          Row() {
            // Avatar
            Column() {
              Text(this.isLoggedIn ? this.userName.charAt(0).toUpperCase() : '?')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
            }
            .width(56)
            .height(56)
            .borderRadius(28)
            .backgroundColor(AppConstants.PRIMARY_COLOR)
            .justifyContent(FlexAlign.Center)

            Column() {
              Text(this.isLoggedIn ? this.userName : 'Guest User')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)

              Text(this.isLoggedIn ? this.userEmail : 'Sign in to sync your data')
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 12 })

            if (this.isLoggedIn) {
              Button() {
                Image($r('app.media.icon_edit'))
                  .width(20)
                  .height(20)
                  .fillColor(AppConstants.TEXT_SECONDARY)
              }
              .width(36)
              .height(36)
              .backgroundColor('transparent')
              .onClick(() => {
                this.pageInfos.pushPathByName('ProfileEdit', null);
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12)
          .margin({ bottom: 16 })

          // Quick actions grid
          if (this.isLoggedIn) {
            Row() {
              this.quickActionItem('Orders', $r('app.media.icon_orders'), () => {
                this.pageInfos.pushPathByName('OrderDetail', null);
              });
              this.quickActionItem('Wishlist', $r('app.media.icon_favorites'), () => {});
              this.quickActionItem('Coupons', $r('app.media.icon_coupon'), () => {});
              this.quickActionItem('History', $r('app.media.icon_history'), () => {});
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceEvenly)
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ bottom: 16 })
          }

          // Menu sections
          Column() {
            Text('Shopping')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            this.menuItem('My Orders', $r('app.media.icon_orders'), () => {
              this.pageInfos.pushPathByName('OrderDetail', null);
            });
            this.menuItem('Wishlist', $r('app.media.icon_favorites'), () => {});
            this.menuItem('Recently Viewed', $r('app.media.icon_history'), () => {});
          }
          .width('100%')
          .padding(12)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12)
          .margin({ bottom: 12 })

          Column() {
            Text('Account Settings')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            this.menuItem('Addresses', $r('app.media.icon_address'), () => {});
            this.menuItem('Payment Methods', $r('app.media.icon_payment'), () => {});
            this.menuItem('Notifications', $r('app.media.icon_notification'), () => {});
          }
          .width('100%')
          .padding(12)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12)
          .margin({ bottom: 12 })

          Column() {
            Text('Support')
              .fontSize(12)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .width('100%')
              .margin({ bottom: 8 })

            this.menuItem('Help Center', $r('app.media.icon_help'), () => {});
            this.menuItem('Contact Us', $r('app.media.icon_contact'), () => {});
            this.menuItem('About', $r('app.media.icon_info'), () => {});
          }
          .width('100%')
          .padding(12)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12)
          .margin({ bottom: 12 })

          // Settings
          Column() {
            this.menuItem('Settings', $r('app.media.icon_settings'), () => {
              this.pageInfos.pushPathByName('Settings', null);
            });
          }
          .width('100%')
          .padding(12)
          .backgroundColor(AppConstants.SURFACE_COLOR)
          .borderRadius(12)
          .margin({ bottom: 16 })

          // Sign in/out button
          Button(this.isLoggedIn ? 'Sign Out' : 'Sign In')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .backgroundColor(this.isLoggedIn ? AppConstants.SURFACE_COLOR : AppConstants.PRIMARY_COLOR)
            .fontColor(this.isLoggedIn ? AppConstants.ERROR_COLOR : Color.White)
            .borderRadius(22)
            .borderWidth(this.isLoggedIn ? 1 : 0)
            .borderColor(AppConstants.ERROR_COLOR)
            .onClick(() => {
              if (this.isLoggedIn) {
                this.isLoggedIn = false;
                this.userName = 'Guest User';
                this.userEmail = '';
              } else {
                // Simulate login
                this.isLoggedIn = true;
                this.userName = 'John Doe';
                this.userEmail = 'john.doe@example.com';
              }
            })

          // App version
          Text('Version 1.0.0')
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ top: 16 })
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

  @Builder
  quickActionItem(title: string, icon: Resource, onClick: () => void) {
    Column() {
      Column() {
        Image(icon)
          .width(24)
          .height(24)
          .fillColor(AppConstants.PRIMARY_COLOR)
      }
      .width(44)
      .height(44)
      .borderRadius(22)
      .backgroundColor('#E3F2FD')
      .justifyContent(FlexAlign.Center)

      Text(title)
        .fontSize(11)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .margin({ top: 6 })
    }
    .onClick(onClick)
  }

  @Builder
  menuItem(title: string, icon: Resource, onClick: () => void) {
    Row() {
      Image(icon)
        .width(20)
        .height(20)
        .fillColor(AppConstants.TEXT_PRIMARY)

      Text(title)
        .fontSize(14)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .layoutWeight(1)
        .margin({ left: 12 })

      Image($r('app.media.icon_chevron_right'))
        .width(16)
        .height(16)
        .fillColor(AppConstants.TEXT_SECONDARY)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .onClick(onClick)
  }
}

@Component
export struct ProfileEditPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @State userName: string = 'John Doe';
  @State userEmail: string = 'john.doe@example.com';
  @State userPhone: string = '+1 234 567 8900';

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

          Text('Edit Profile')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // Placeholder for symmetry
          Column().width(36)
        }
        .width('100%')
        .height(48)
        .padding({ left: 8, right: 8 })
        .backgroundColor(AppConstants.SURFACE_COLOR)

        Scroll() {
          Column() {
            // Avatar section
            Column() {
              Column() {
                Text(this.userName.charAt(0).toUpperCase())
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
              }
              .width(80)
              .height(80)
              .borderRadius(40)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .justifyContent(FlexAlign.Center)

              Text('Change Photo')
                .fontSize(12)
                .fontColor(AppConstants.PRIMARY_COLOR)
                .margin({ top: 8 })
            }
            .width('100%')
            .padding(24)
            .alignItems(HorizontalAlign.Center)

            // Form fields
            this.formField('Name', this.userName, (value: string) => {
              this.userName = value;
            });
            this.formField('Email', this.userEmail, (value: string) => {
              this.userEmail = value;
            });
            this.formField('Phone', this.userPhone, (value: string) => {
              this.userPhone = value;
            });

            Button('Save Changes')
              .width('100%')
              .height(44)
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .borderRadius(22)
              .margin({ top: 24 })
              .onClick(() => {
                this.pageInfos.pop();
              })
          }
          .padding(16)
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
  formField(label: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .width('100%')
        .margin({ bottom: 6 })

      TextInput({ text: value })
        .fontSize(14)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .backgroundColor(AppConstants.SURFACE_COLOR)
        .borderRadius(8)
        .height(44)
        .padding({ left: 12, right: 12 })
        .onChange(onChange)
    }
    .width('100%')
    .margin({ bottom: 16 })
  }
}
