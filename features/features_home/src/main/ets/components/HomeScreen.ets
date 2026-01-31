import { AppConstants, Cart, RawProduct, ProductDataService, mapRawProductToProduct } from 'commons_lib';
import {
  FlashSaleBanner,
  FreeShippingBanner,
  SectionHeader,
  ProductHorizontalList,
  ProductGrid
} from './HomeScreenSections';

@Entry
@Component
export struct HomeScreen {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;
  @Consume products: RawProduct[];
  @Consume selectedProduct: RawProduct | null;

  @State featuredProducts: RawProduct[] = [];
  @State flashSaleProducts: RawProduct[] = [];
  @State newArrivals: RawProduct[] = [];
  @State isRefreshing: boolean = false;

  aboutToAppear(): void {
    this.loadProducts();
  }

  loadProducts(): void {
    const dataService = ProductDataService.getInstance();
    this.featuredProducts = dataService.getBestSellers(6);
    this.flashSaleProducts = dataService.getDiscountedProducts().slice(0, 4);
    this.newArrivals = dataService.getNewArrivals().slice(0, 4);
  }

  private showToast(message: string): void {
    try {
      const prompt = this.getUIContext()?.getPromptAction();
      if (prompt) {
        prompt.showToast({ message });
      }
    } catch (error) {
      console.warn('Toast failed', error);
    }
  }

  build() {
    Column() {
      Row() {
        Text('E-Shop')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)

        Blank()

        Image($r('app.media.icon_notification'))
          .width(24)
          .height(24)
          .fillColor(AppConstants.TEXT_PRIMARY)
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppConstants.SURFACE_COLOR)

      Refresh({ refreshing: $$this.isRefreshing }) {
        Scroll() {
          Column() {
            FlashSaleBanner()
            FreeShippingBanner()

            if (this.flashSaleProducts.length > 0) {
              SectionHeader({ title: 'Flash Sale', subtitle: 'Limited Time!' })
              ProductHorizontalList({
                products: this.flashSaleProducts,
                getStockLabel: (product: RawProduct) => this.getStockLabel(product),
                onSelectProduct: (product: RawProduct) => {
                  this.selectedProduct = product;
                  this.pageInfos.pushPathByName('ProductDetail', null);
                }
              })
            }

            if (this.newArrivals.length > 0) {
              SectionHeader({ title: 'New Arrivals', subtitle: 'Fresh picks' })
              ProductHorizontalList({
                products: this.newArrivals,
                getStockLabel: (product: RawProduct) => this.getStockLabel(product),
                onSelectProduct: (product: RawProduct) => {
                  this.selectedProduct = product;
                  this.pageInfos.pushPathByName('ProductDetail', null);
                }
              })
            }

            SectionHeader({ title: 'Recommended', subtitle: 'Top picks for you' })
            ProductGrid({
              products: this.featuredProducts,
              getStockLabel: (product: RawProduct) => this.getStockLabel(product),
              onSelectProduct: (product: RawProduct) => {
                this.selectedProduct = product;
                this.pageInfos.pushPathByName('ProductDetail', null);
              },
              onAddToCart: (product: RawProduct) => {
                this.cart.addItem(mapRawProductToProduct(product));
                this.showToast('Added to cart');
                console.info(`Added ${product.title} to cart`);
              }
            })
          }
          .padding({ bottom: 36 })
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .onRefreshing(() => {
        setTimeout(() => {
          this.loadProducts();
          this.isRefreshing = false;
        }, 1500);
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  getStockLabel(product: RawProduct): string {
    if (product.isAlmostSoldOut) {
      return 'Almost Sold Out';
    }
    if (product.isAboutToBeExhausted) {
      return 'Low Stock';
    }
    return '';
  }
}
