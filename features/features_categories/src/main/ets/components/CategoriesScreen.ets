import { AppConstants, RawProduct, ProductDataService, getRawProductImage } from 'commons_lib';

@Component
export struct CategoriesScreen {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume categories: string[];
  @Consume selectedProduct: RawProduct | null;

  @State selectedCategoryIndex: number = 0;
  @State categoryProducts: RawProduct[] = [];

  aboutToAppear(): void {
    if (this.categories.length > 0) {
      this.loadCategoryProducts(this.categories[0]);
    }
  }

  loadCategoryProducts(category: string): void {
    const dataService = ProductDataService.getInstance();
    // Get products for selected category (via subcategories mapping if available)
    this.categoryProducts = dataService.getProductsByCategory(category);

    // If no exact match, show best sellers
    if (this.categoryProducts.length === 0) {
      this.categoryProducts = dataService.getBestSellers(10);
    }
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('Categories')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .justifyContent(FlexAlign.Center)

      // Main content - Side tabs with product grid
      Row() {
        // Side category tabs
        List() {
          ForEach(this.categories, (category: string, index: number) => {
            ListItem() {
              Column() {
                Text(category)
                  .fontSize(11)
                  .fontColor(this.selectedCategoryIndex === index ?
                    AppConstants.PRIMARY_COLOR : AppConstants.TEXT_PRIMARY)
                  .maxLines(2)
                  .textAlign(TextAlign.Center)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .height(60)
              .padding(6)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(this.selectedCategoryIndex === index ?
                '#E3F2FD' : 'transparent')
              .borderRadius(8)
              .onClick(() => {
                this.selectedCategoryIndex = index;
                this.loadCategoryProducts(category);
              })
            }
          }, (item: string, index: number) => item)
        }
        .width(80)
        .height('100%')
        .backgroundColor(AppConstants.SURFACE_COLOR)
        .scrollBar(BarState.Off)

        // Products grid
        Scroll() {
          Column() {
            // Category header
            Row() {
              Text(this.categories[this.selectedCategoryIndex] || '')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)

              Text(`${this.categoryProducts.length} products`)
                .fontSize(11)
                .fontColor(AppConstants.TEXT_SECONDARY)
                .margin({ left: 8 })
            }
            .width('100%')
            .padding(12)

            // Products
            if (this.categoryProducts.length === 0) {
              Column() {
                Image($r('app.media.icon_categories'))
                  .width(48)
                  .height(48)
                  .fillColor(AppConstants.TEXT_SECONDARY)

                Text('No products in this category')
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)
                  .margin({ top: 12 })
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center)
            } else {
              // Two column grid
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(this.categoryProducts, (product: RawProduct) => {
                  this.productCard(product);
                }, (item: string, index: number) => item)
              }
              .padding({ left: 8, right: 8 })
            }
          }
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  @Builder
  productCard(product: RawProduct) {
    Column() {
      // Product Image
      Stack() {
        Image(getRawProductImage(product))
          .width('100%')
          .height(90)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        if (product.discountRate > 0) {
          Text(`-${product.discountRate}%`)
            .fontSize(9)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 4, y: 4 })
        }

        if (product.hasFreeShipping) {
          Text('Free Ship')
            .fontSize(8)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.SUCCESS_COLOR)
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 4, y: 74 })
        }

        if (product.isAlmostSoldOut || product.isAboutToBeExhausted) {
          Text(product.isAlmostSoldOut ? 'Almost Sold Out' : 'Low Stock')
            .fontSize(8)
            .fontColor(Color.White)
            .backgroundColor('#FF6B00')
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 4, y: 60 })
        }
      }
      .width('100%')

      Text(product.title)
        .fontSize(11)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 6 })
        .width('100%')

      Row() {
        Text(`$${product.price.toFixed(2)}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)

        if (product.rrp > 0 && product.rrp > product.price) {
          Text(`$${product.rrp.toFixed(2)}`)
            .fontSize(9)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .decoration({ type: TextDecorationType.LineThrough })
            .margin({ left: 4 })
        }
      }
      .width('100%')
      .margin({ top: 4 })

      Row() {
        Text(product.starScore.toString() + ' *')
          .fontSize(9)
          .fontColor('#FFB800')
        Text(` | ${product.soldCount} sold`)
          .fontSize(9)
          .fontColor(AppConstants.TEXT_SECONDARY)
      }
      .width('100%')
      .margin({ top: 2 })
    }
    .width('48%')
    .padding(8)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.selectedProduct = product;
      this.pageInfos.pushPathByName('ProductDetail', null);
    })
  }
}
