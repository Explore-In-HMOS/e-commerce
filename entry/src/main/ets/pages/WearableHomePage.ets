import { Cart, RawProduct, RecentlyViewedItem, RecentlyViewedManager, WishlistManager, getRawProductImage } from 'commons_lib';

// Wearable Home Page
@Component
export struct WearableHomePage {
  @Prop products: RawProduct[] = [];
  @Link cart: Cart;
  onBack: () => void = () => {
  };

  onProductTap: (product: RawProduct) => void = () => {
  };

  onAddToCart: (product: RawProduct) => void = () => {
  };

  onToggleWishlist: (product: RawProduct) => void = () => {
  };

  @State featuredProducts: RawProduct[] = [];
  @State recentlyViewed: RecentlyViewedItem[] = [];
  @State flashSaleHours: number = 5;
  @State flashSaleMinutes: number = 23;
  @State flashSaleSeconds: number = 45;
   isRefreshing: boolean = false;
  private timerInterval: number = -1;
  private recentlyViewedManager: RecentlyViewedManager = RecentlyViewedManager.getInstance();
  private wishlistManager: WishlistManager = WishlistManager.getInstance();

  aboutToAppear(): void {
    this.featuredProducts = this.products.slice(0, 6);
    this.recentlyViewed = this.recentlyViewedManager.getItems(4);
    this.startFlashSaleTimer();
  }

  aboutToDisappear(): void {
    if (this.timerInterval >= 0) {
      clearInterval(this.timerInterval);
    }
  }

  private startFlashSaleTimer(): void {
    this.timerInterval = setInterval(() => {
      if (this.flashSaleSeconds > 0) {
        this.flashSaleSeconds--;
      } else if (this.flashSaleMinutes > 0) {
        this.flashSaleMinutes--;
        this.flashSaleSeconds = 59;
      } else if (this.flashSaleHours > 0) {
        this.flashSaleHours--;
        this.flashSaleMinutes = 59;
        this.flashSaleSeconds = 59;
      }
    }, 1000);
  }

  private formatTime(value: number): string {
    return value.toString().padStart(2, '0');
  }

  build() {
    Column() {
      this.wearableHeader('Home');

      Scroll() {
        Column() {
          // Flash Sale Banner with Countdown
          Column() {
            Row() {
              Column() {
                Text('⚡ FLASH SALE')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFD700')
                Text('Up to 50% OFF')
                  .fontSize(11)
                  .fontColor(Color.White)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              // Countdown Timer
              Row() {
                this.timerBox(this.formatTime(this.flashSaleHours));
                Text(':').fontSize(12).fontColor(Color.White).margin({ left: 2, right: 2 })
                this.timerBox(this.formatTime(this.flashSaleMinutes));
                Text(':').fontSize(12).fontColor(Color.White).margin({ left: 2, right: 2 })
                this.timerBox(this.formatTime(this.flashSaleSeconds));
              }
            }
            .width('100%')
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#E74C3C')
          .borderRadius(12)
          .margin({ bottom: 12 })

          // Recently Viewed Section
          if (this.recentlyViewed.length > 0) {
            Text('Recently Viewed')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#888888')
              .width('100%')
              .margin({ bottom: 6 })

            Scroll() {
              Row() {
                ForEach(this.recentlyViewed, (item: RecentlyViewedItem) => {
                  Column() {
                    Column()
                      .width(50)
                      .height(50)
                      .backgroundColor('#1A1A2E')
                      .borderRadius(10)

                    Text(`$` + item.productPrice.toFixed(0))
                      .fontSize(10)
                      .fontColor('#4ECDC4')
                      .margin({ top: 4 })
                  }
                  .margin({ right: 10 })
                  .onClick(() => {
                    const product = this.products.find((p: RawProduct) => p.id === item.productId);
                    if (product) {
                      this.onProductTap(product);
                    }
                  })
                }, (item: RecentlyViewedItem) => item.productId.toString())
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .margin({ bottom: 12 })
          }

          Text('Featured')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .width('100%')
            .margin({ bottom: 8 })

          ForEach(this.featuredProducts, (product: RawProduct) => {
            this.productListItem(product);
          }, (product: RawProduct) => product.id.toString())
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
  timerBox(value: string) {
    Text(value)
      .fontSize(11)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.White)
      .backgroundColor('#00000040')
      .borderRadius(4)
      .padding({
        left: 4,
        right: 4,
        top: 2,
        bottom: 2
      })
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

  @Builder
  productListItem(product: RawProduct) {
    Row() {
      Stack() {
        Image(getRawProductImage(product))
          .width(50)
          .height(50)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)

        // Wishlist heart icon
        Text(this.wishlistManager.isInWishlist(product.id) ? '♥' : '♡')
          .fontSize(12)
          .fontColor(this.wishlistManager.isInWishlist(product.id) ? '#E91E63' : '#FFFFFF80')
          .position({ x: 2, y: 2 })
          .onClick(() => {
            this.onToggleWishlist(product);
          })
      }

      Column() {
        Text(product.title)
          .fontSize(12)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$` + product.price.toFixed(2))
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4ECDC4')

          if (product.discountRate > 0) {
            Text(`-` + product.discountRate.toString() + `%`)
              .fontSize(10)
              .fontColor('#E74C3C')
              .margin({ left: 6 })
          }
        }
        .margin({ top: 4 })

        Row() {
          Text(product.starScore.toString() + ' ★')
            .fontSize(10)
            .fontColor('#FFD700')
          Text(` | ` + product.soldCount.toString() + ` sold`)
            .fontSize(9)
            .fontColor('#666666')
        }
        .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })

      Button() {
        Text('+')
          .fontSize(16)
          .fontColor(Color.White)
      }
      .width(28)
      .height(28)
      .backgroundColor('#4ECDC4')
      .borderRadius(14)
      .onClick(() => {
        this.onAddToCart(product);
      })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onProductTap(product);
    })
  }
}
