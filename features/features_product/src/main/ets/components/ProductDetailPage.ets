import { AppConstants, Cart, mapRawProductToProduct, ProductDataService, RawProduct, WishlistManager } from 'commons_lib';
import { ProductDetailSectionCard } from './ProductDetailSectionCard';
import { ProductImageCard } from './ProductImageCard';
import { ProductDetailActions } from './ProductDetailActions';
import { ProductRating } from './ProductRating';

@Component
export struct ProductDetailPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;
  @Consume selectedProduct: RawProduct | null;
  @State quantity: number = 1;
  @State productImages: string[] = [];
  @State isInWishlist: boolean = false;
  private wishlistManager: WishlistManager = WishlistManager.getInstance();

  aboutToAppear(): void {
    if (this.selectedProduct === null) {return;}
    this.isInWishlist = this.wishlistManager.isInWishlist(this.selectedProduct.id);
    const dataService = ProductDataService.getInstance();
    const images = dataService.getProductImages(this.selectedProduct.id);
    this.productImages = images.length > 0 ? images : [this.getFallbackImageName(this.selectedProduct)];
  }

  private showToast(message: string): void {
    try {
      this.getUIContext()?.getPromptAction()?.showToast({ message });
    } catch (error) {
      console.warn('Toast failed', error);
    }
  }

  private toggleWishlist(): void {
    if (this.selectedProduct === null) {return;}
    const isNowInWishlist = this.wishlistManager.toggleItem(
      this.selectedProduct.id,
      this.selectedProduct.title,
      this.selectedProduct.price,
      this.selectedProduct.id.toString()
    );
    this.isInWishlist = isNowInWishlist;
    this.showToast(isNowInWishlist ? 'Added to favorites' : 'Removed from favorites');
  }

  build() {
    NavDestination() {
      Column() {
        if (this.selectedProduct === null) {
          Column() {
            Text('Product not found').fontSize(14).fontColor(AppConstants.TEXT_SECONDARY)
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        } else {
          this.headerBuilder();

          Scroll() {
            Column() {
              ProductImageCard({
                productId: this.selectedProduct.id,
                productImages: this.productImages,
                discountRate: this.selectedProduct.discountRate,
                isNewArrival: this.selectedProduct.isNewArrival,
                stockLabel: this.getStockLabel(this.selectedProduct)
              })

              this.brandBadgeBuilder();
              this.productTitleBuilder();
              this.priceRowBuilder();

              ProductRating({
                starScore: this.selectedProduct.starScore,
                voteCount: this.selectedProduct.voteCount
              })

              ProductDetailSectionCard({ title: 'STOCK' }) {
                Text(this.getStockText(this.selectedProduct!))
                  .fontSize(12)
                  .fontColor(AppConstants.DETAIL_SUCCESS)
                  .fontWeight(FontWeight.Medium)
                  .alignSelf(ItemAlign.Start)
              }

              ProductDetailSectionCard({ title: 'SELLER' }) {
                Text(this.selectedProduct!.supplierId)
                  .fontSize(12)
                  .fontColor(AppConstants.DETAIL_TEXT_MUTED)
                  .fontWeight(FontWeight.Medium)
                  .alignSelf(ItemAlign.Start)
              }

              ProductDetailSectionCard({ title: 'SPECIFICATIONS' }) {
                this.specificationsBuilder();
              }

              ProductDetailSectionCard({ title: 'SHIPPING' }) {
                this.shippingBuilder();
              }

              ProductDetailSectionCard({ title: 'REVIEWS' }) {
                this.reviewsSummaryBuilder();
              }

              ProductDetailActions({
                quantity: this.quantity,
                price: this.selectedProduct.price,
                onAddToCart: () => {
                  this.cart.addItem(mapRawProductToProduct(this.selectedProduct!), this.quantity);
                  this.showToast('Added to cart');
                  this.pageInfos.pop();
                },
                onView3D: () => { this.pageInfos.pushPathByName('Product3D', null); }
              })

              Blank().height(80)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .padding({ top: 2, bottom: 24 })
          }
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Off)
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppConstants.DETAIL_BACKGROUND)
    }
    .hideTitleBar(true)
  }

  @Builder
  headerBuilder() {
    Row() {
      Button() {
        Image($r('app.media.icon_back')).width(30).height(30).fillColor('#fff')
      }
      .width(36)
      .height(36)
      .backgroundColor('transparent')
      .onClick(() => { this.pageInfos.pop(); })

      Blank()

      Button() {
        Image($r('app.media.icon_favorites'))
          .width(30)
          .height(30)
          .fillColor(this.isInWishlist ? AppConstants.DETAIL_WISHLIST_SELECTED_TEXT : AppConstants.DETAIL_TEXT_PRIMARY)
      }
      .width(36)
      .height(36)
      .backgroundColor(this.isInWishlist ? AppConstants.DETAIL_WISHLIST_SELECTED_BG : 'transparent')
      .borderRadius(18)
      .onClick(() => { this.toggleWishlist(); })

      Button() {
        Image($r('app.media.icon_cart')).width(30).height(30).fillColor(AppConstants.DETAIL_TEXT_PRIMARY)
      }
      .width(36)
      .height(36)
      .backgroundColor('transparent')
      .onClick(() => {
        if (this.selectedProduct) {
          this.cart.addItem(mapRawProductToProduct(this.selectedProduct));
          this.showToast('Added to cart');
        }
      })
    }
    .width('70%')
    .height(48)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.Transparent)
  }

  @Builder
  brandBadgeBuilder() {
    Stack() {
      Stack() {}
        .width(64)
        .height(64)
        .borderRadius(16)
        .backgroundColor(AppConstants.DETAIL_CARD)
        .border({ width: 1, color: AppConstants.DETAIL_CARD_BORDER })

      Text(this.getSellerInitials(this.selectedProduct!.supplierId))
        .fontSize(16)
        .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
    }
    .width(64)
    .height(64)
    .margin({ bottom: 16 })
  }

  @Builder
  productTitleBuilder() {
    Text(this.selectedProduct!.title)
      .fontSize(15)
      .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
      .fontWeight(FontWeight.Bold)
      .margin({ bottom: 8 })
  }

  @Builder
  priceRowBuilder() {
    Row() {
      Text(`$${this.selectedProduct!.price.toFixed(2)}`)
        .fontSize(18)
        .fontColor(AppConstants.DETAIL_SUCCESS)
        .fontWeight(FontWeight.Medium)

      if (this.selectedProduct!.rrp > 0 && this.selectedProduct!.rrp > this.selectedProduct!.price) {
        Text(`$${this.selectedProduct!.rrp.toFixed(2)}`)
          .fontSize(14)
          .fontColor(AppConstants.DETAIL_TEXT_SECONDARY)
          .margin({ left: 8 })
          .decoration({ type: TextDecorationType.LineThrough })
      }

      if (this.selectedProduct!.discountRate > 0) {
        Row() {
          Text(`-${this.selectedProduct!.discountRate}%`)
            .fontSize(10)
            .fontColor(AppConstants.DETAIL_DISCOUNT_TEXT)
            .fontWeight(FontWeight.Bold)
        }
        .padding({ left: 6, right: 6 })
        .height(18)
        .backgroundColor(AppConstants.DETAIL_ACCENT_RED)
        .borderRadius(9)
        .margin({ left: 8 })
      }
    }
    .justifyContent(FlexAlign.Center)
    .margin({ bottom: 10 })
  }

  @Builder
  specificationsBuilder() {
    Column() {
      this.specRow('Category', this.selectedProduct!.subCategoryId);
      this.specRow('Seller', this.selectedProduct!.supplierId);
      this.specRow('Monthly Sales', `${this.selectedProduct!.monthlySalesIncrease}%`);
      this.specRow('Total Sold', `${this.selectedProduct!.soldCount}`);
      this.specRow('Free Shipping', this.selectedProduct!.hasFreeShipping ? 'Yes' : 'No');
      this.specRow('Fast Delivery', this.selectedProduct!.hasFastestDelivery ? 'Yes' : 'No');
      this.specRow('Stock', this.getStockText(this.selectedProduct!));
    }
  }

  @Builder
  shippingBuilder() {
    Column() {
      if (this.selectedProduct!.hasFreeShipping) {
        this.shippingRow('Free Shipping', AppConstants.DETAIL_SUCCESS);
      } else {
        this.shippingRow('Standard Shipping Available', AppConstants.DETAIL_TEXT_MUTED);
      }
      if (this.selectedProduct!.hasFastestDelivery) {
        this.shippingRow('Fast Delivery Option', AppConstants.DETAIL_ACCENT_BLUE);
      } else {
        this.shippingRow('Estimated delivery: 5-10 business days', AppConstants.DETAIL_TEXT_MUTED);
      }
    }.alignItems(HorizontalAlign.Start)
  }

  @Builder
  reviewsSummaryBuilder() {
    Column() {
      Text(`${this.selectedProduct!.voteCount} Reviews`)
        .fontSize(12)
        .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 6 })
      Text('Customer reviews are not available yet.')
        .fontSize(12)
        .fontColor(AppConstants.DETAIL_TEXT_MUTED)
        .textAlign(TextAlign.Start)
    }
  }

  @Builder
  specRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(12).fontColor(AppConstants.DETAIL_TEXT_SECONDARY)
      Blank()
      Text(value).fontSize(12).fontColor(AppConstants.DETAIL_TEXT_MUTED).fontWeight(FontWeight.Medium)
    }.width('100%').margin({ bottom: 8 })
  }

  @Builder
  shippingRow(text: string, color: string) {
    Row() {
      Text('*').fontSize(12).fontColor(color).margin({ right: 6 })
      Text(text).fontSize(12).fontColor(AppConstants.DETAIL_TEXT_MUTED)
    }.margin({ bottom: 6 })
  }

  private getStockLabel(product: RawProduct): string {
    if (product.isAlmostSoldOut) {return 'Almost Sold Out';}
    if (product.isAboutToBeExhausted) {return 'Low Stock';}
    return '';
  }

  private getStockText(product: RawProduct): string {
    return this.getStockLabel(product) || 'In Stock';
  }

  private getSellerInitials(sellerId: string): string {
    if (sellerId.trim().length === 0) {return 'NA';}
    const parts = sellerId.trim().split(' ');
    if (parts.length === 1) {return parts[0].slice(0, 2).toUpperCase();}
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  private getFallbackImageName(product: RawProduct): string {
    return `${Math.max(1, product.imageIndex + 1)}.png`;
  }
}
