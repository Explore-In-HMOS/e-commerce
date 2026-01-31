import { getRawProductImage, ProductDataService, RawProduct, RawSubcategory } from 'commons_lib';

// Wearable Categories Page with subcategory navigation
@Component
export struct WearableCategoriesPage {
  @Prop categories: string[] = [];
  @Prop products: RawProduct[] = [];

  onBack: () => void = () => {
  };

  onProductTap: (product: RawProduct) => void = () => {
  };

  onAddToCart: (product: RawProduct) => void = () => {
  };

  @State viewMode: string = 'categories';
  @State selectedCategory: string = '';
  @State selectedSubcategory: string = '';
  @State subcategories: RawSubcategory[] = [];
  @State categoryProducts: RawProduct[] = [];
  private dataService: ProductDataService = ProductDataService.getInstance();

  loadSubcategories(category: string): void {
    this.selectedCategory = category;
    this.subcategories = this.dataService.getSubcategoriesByCategory(category);

    if (this.subcategories.length > 0) {
      this.viewMode = 'subcategories';
    } else {
      // No subcategories, show products directly
      this.categoryProducts = this.dataService.getProductsByCategory(category);
      this.viewMode = 'products';
    }
  }

  loadProducts(subcategoryName: string): void {
    this.selectedSubcategory = subcategoryName;
    this.categoryProducts = this.products.filter((p: RawProduct) =>
    p.subCategoryId.toLowerCase() === subcategoryName.toLowerCase()
    );
    this.viewMode = 'products';
  }

  goBack(): void {
    if (this.viewMode === 'products' && this.subcategories.length > 0) {
      this.viewMode = 'subcategories';
    } else if (this.viewMode === 'products' || this.viewMode === 'subcategories') {
      this.viewMode = 'categories';
      this.selectedCategory = '';
      this.selectedSubcategory = '';
    } else {
      this.onBack();
    }
  }

  getHeaderTitle(): string {
    if (this.viewMode === 'products') {
      return this.selectedSubcategory || this.selectedCategory;
    } else if (this.viewMode === 'subcategories') {
      return this.selectedCategory;
    }
    return 'Browse';
  }

  build() {
    Column() {

      this.wearableHeader(this.getHeaderTitle());

      Scroll() {
        Column() {
          if (this.viewMode === 'categories') {
            this.categoriesView();
          } else if (this.viewMode === 'subcategories') {
            this.subcategoriesView();
          } else {
            this.productsView();
          }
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
  categoriesView() {
    ForEach(this.categories, (category: string, index: number) => {
      Row() {
        Column() {
          Text(category.charAt(0))
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width(40)
        .height(40)
        .backgroundColor(this.getCategoryColor(index))
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(category)
            .fontSize(13)
            .fontColor(Color.White)
          Text(`${this.dataService.getSubcategoriesByCategory(category).length} subcategories`)
            .fontSize(10)
            .fontColor('#666666')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })

        Text('>')
          .fontSize(14)
          .fontColor('#4ECDC4')
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#1A1A2E')
      .borderRadius(12)
      .margin({ bottom: 8 })
      .onClick(() => {
        this.loadSubcategories(category);
      })
    }, (item: string, index: number) => item)
  }

  @Builder
  subcategoriesView() {
    Text(`${this.subcategories.length} subcategories`)
      .fontSize(11)
      .fontColor('#666666')
      .width('100%')
      .margin({ bottom: 8 })

    ForEach(this.subcategories, (sub: RawSubcategory, index: number) => {
      Row() {
        Column() {
          Text(sub.name.charAt(0))
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width(36)
        .height(36)
        .backgroundColor(this.getCategoryColor(index + 3))
        .borderRadius(18)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(sub.name)
            .fontSize(12)
            .fontColor(Color.White)
          if (sub.isHot === 1) {
            Text('🔥 Hot')
              .fontSize(9)
              .fontColor('#FF6B35')
              .margin({ top: 2 })
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })

        Text('>')
          .fontSize(14)
          .fontColor('#4ECDC4')
      }
      .width('100%')
      .padding(10)
      .backgroundColor('#1A1A2E')
      .borderRadius(10)
      .margin({ bottom: 6 })
      .onClick(() => {
        this.loadProducts(sub.name);
      })
    }, (item: string, index: number) => item)
  }

  @Builder
  productsView() {
    Text(`${this.categoryProducts.length} products`)
      .fontSize(11)
      .fontColor('#666666')
      .width('100%')
      .margin({ bottom: 8 })

    if (this.categoryProducts.length === 0) {
      Column() {
        Text('No products found')
          .fontSize(12)
          .fontColor('#666666')
      }
      .width('100%')
      .height(100)
      .justifyContent(FlexAlign.Center)
    } else {
      ForEach(this.categoryProducts, (product: RawProduct) => {
        this.categoryProductItem(product);
      }, (product: RawProduct) => product.id.toString())
    }
  }

  getCategoryColor(index: number): string {
    const colors: string[] = ['#E74C3C', '#3498DB', '#9B59B6', '#27AE60', '#F39C12', '#1ABC9C'];
    return colors[index % colors.length];
  }

  @Builder
  categoryProductItem(product: RawProduct) {
    Row() {
      Image(getRawProductImage(product))
        .width(44)
        .height(44)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      Column() {
        Text(product.title)
          .fontSize(11)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$` + product.price.toFixed(2))
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4ECDC4')
          Text(`  ` + product.starScore.toFixed(1) + ` ★`)
            .fontSize(10)
            .fontColor('#FFD700')
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#1A1A2E')
    .borderRadius(10)
    .margin({ bottom: 6 })
    .onClick(() => {
      this.onProductTap(product);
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
}

