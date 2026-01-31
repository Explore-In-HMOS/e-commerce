import { AppConstants, Product, Cart, getProductById } from 'commons_lib';

// Product Detail Page - Compact layout for wearable
@Component
export struct MainPage {
  @State product: Product | null = null;
  @State quantity: number = 1;
  @State showAddedConfirmation: boolean = false;
  @Prop productId: number = 0;
  @Link cart: Cart;
  onBack: () => void = () => {};
  onCheckout: () => void = () => {};

  aboutToAppear(): void {
    if (this.productId > 0) {
      this.product = getProductById(this.productId) ?? null;
    }
  }

  build() {
    Column() {
      if (this.product) {
        // Header with back button
        Row() {
          Button() {
            Image($r('app.media.icon_back'))
              .width(20)
              .height(20)
              .fillColor(AppConstants.TEXT_PRIMARY)
          }
          .width(32)
          .height(32)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.onBack();
          })

          Text('Product')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Column().width(32)
        }
        .width('100%')
        .padding(8)

        Scroll() {
          Column() {
            // Product Image
            Stack({ alignContent: Alignment.TopEnd }) {
              Image(this.product.image)
                .width('100%')
                .height(120)
                .objectFit(ImageFit.Cover)
                .borderRadius(12)

              // Discount Badge
              if (this.product.getDiscountPercentage() > 0) {
                Text(`-` + this.product.getDiscountPercentage() + `%`)
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(AppConstants.ERROR_COLOR)
                  .borderRadius(8)
                  .margin(8)
              }
            }
            .width('100%')

            // Product Info
            Column() {
              Text(this.product.name)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')

              // Price Row
              Row() {
                Text(`$` + this.product.price.toFixed(2))
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.PRIMARY_COLOR)

                if (this.product.originalPrice > this.product.price) {
                  Text(`$` + this.product.originalPrice.toFixed(2))
                    .fontSize(14)
                    .fontColor(AppConstants.TEXT_SECONDARY)
                    .decoration({ type: TextDecorationType.LineThrough })
                    .margin({ left: 8 })
                }
              }
              .width('100%')
              .margin({ top: 8 })

              // Rating and Sold
              Row() {
                Row() {
                  Image($r('app.media.icon_star'))
                    .width(14)
                    .height(14)
                    .fillColor('#FFD700')
                  Text(this.product.rating.toFixed(1))
                    .fontSize(12)
                    .fontColor(AppConstants.TEXT_PRIMARY)
                    .margin({ left: 4 })
                }

                Text(this.product.soldCount)
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)
                  .margin({ left: 12 })
              }
              .width('100%')
              .margin({ top: 8 })

              // Stock Indicator
              Row() {
                Circle()
                  .width(8)
                  .height(8)
                  .fill(this.product.isInStock() ?
                    (this.product.isLowStock() ? AppConstants.WARNING_COLOR : AppConstants.SUCCESS_COLOR) :
                    AppConstants.ERROR_COLOR)

                Text(this.product.isInStock() ?
                  (this.product.isLowStock() ? `Only ` + this.product.stock + ` left` : `In Stock`) :
                  `Out of Stock`)
                  .fontSize(12)
                  .fontColor(this.product.isInStock() ? AppConstants.TEXT_PRIMARY : AppConstants.ERROR_COLOR)
                  .margin({ left: 6 })
              }
              .width('100%')
              .margin({ top: 8 })

              // Description
              Text('Description')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')
                .margin({ top: 16 })

              Text(this.product.description)
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .width('100%')
                .margin({ top: 4 })

              // Specifications
              Text('Category')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width('100%')
                .margin({ top: 16 })

              Text(this.product.category)
                .fontSize(12)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .width('100%')
                .margin({ top: 4 })
            }
            .width('100%')
            .padding(12)
          }
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // Bottom Action Bar
        Column() {
          // Quantity Selector
          Row() {
            Text('Qty:')
              .fontSize(14)
              .fontColor(AppConstants.TEXT_SECONDARY)

            Row() {
              Button('-')
                .width(28)
                .height(28)
                .fontSize(16)
                .backgroundColor(AppConstants.SURFACE_COLOR)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .onClick(() => {
                  if (this.quantity > 1) {this.quantity--;}
                })

              Text(this.quantity.toString())
                .fontSize(14)
                .fontColor(AppConstants.TEXT_PRIMARY)
                .width(32)
                .textAlign(TextAlign.Center)

              Button('+')
                .width(28)
                .height(28)
                .fontSize(16)
                .backgroundColor(AppConstants.PRIMARY_COLOR)
                .fontColor(Color.White)
                .onClick(() => {
                  if (this.product && this.quantity < this.product.stock) {
                    this.quantity++;
                  }
                })
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 8 })

          // Action Buttons
          Row() {
            Button('Add to Cart')
              .layoutWeight(1)
              .height(40)
              .fontSize(14)
              .backgroundColor(AppConstants.SURFACE_COLOR)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .borderRadius(20)
              .margin({ right: 8 })
              .onClick(() => {
                if (this.product) {
                  this.cart.addItem(this.product, this.quantity);
                  this.showAddedConfirmation = true;
                  setTimeout(() => {
                    this.showAddedConfirmation = false;
                  }, 2000);
                }
              })

            Button('Buy Now')
              .layoutWeight(1)
              .height(40)
              .fontSize(14)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .fontColor(Color.White)
              .borderRadius(20)
              .onClick(() => {
                if (this.product) {
                  this.cart.addItem(this.product, this.quantity);
                  this.onCheckout();
                }
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(12)
        .backgroundColor(AppConstants.SURFACE_COLOR)

        // Added to Cart Confirmation
        if (this.showAddedConfirmation) {
          Row() {
            Image($r('app.media.icon_check'))
              .width(20)
              .height(20)
              .fillColor(AppConstants.SUCCESS_COLOR)

            Text('Added to cart!')
              .fontSize(14)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .margin({ left: 8 })
          }
          .width('80%')
          .padding(12)
          .backgroundColor('#2D2D2D')
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .position({ x: '10%', y: '40%' })
        }
      } else {
        // Loading or Error State
        Column() {
          Text('Product not found')
            .fontSize(14)
            .fontColor(AppConstants.TEXT_SECONDARY)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }
}

// Compact Product Card for Product List
@Component
export struct CompactProductCard {
  @ObjectLink product: Product;
  onTap: () => void = () => {};

  build() {
    Column() {
      Image(this.product.image)
        .width('100%')
        .height(80)
        .objectFit(ImageFit.Cover)
        .borderRadius({ topLeft: 12, topRight: 12 })

      Column() {
        Text(this.product.name)
          .fontSize(11)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$${this.product.price.toFixed(2)}`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.PRIMARY_COLOR)

          if (this.product.getDiscountPercentage() > 0) {
            Text(`-${this.product.getDiscountPercentage()}%`)
              .fontSize(9)
              .fontColor(AppConstants.SUCCESS_COLOR)
              .margin({ left: 4 })
          }
        }
        .margin({ top: 4 })

        // Rating
        Row() {
          Image($r('app.media.icon_star'))
            .width(10)
            .height(10)
            .fillColor('#FFD700')

          Text(this.product.rating.toFixed(1))
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ left: 2 })
        }
        .margin({ top: 4 })
      }
      .width('100%')
      .padding(8)
      .alignItems(HorizontalAlign.Start)
    }
    .width(110)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ right: 8 })
    .onClick(() => {
      this.onTap();
    })
  }
}
