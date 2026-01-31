import { RawProduct, WishlistItem, WishlistManager, createRawProductFromWishlistItem } from 'commons_lib';

// Wearable Wishlist/Favorites Page
@Component
export struct WearableWishlistPage {
  onBack: () => void = () => {
  };

  onProductTap: (product: RawProduct) => void = () => {
  };

  onAddToCart: (product: RawProduct) => void = () => {
  };

  @State wishlistItems: WishlistItem[] = [];
  @State isLoading: boolean = true;
  private wishlistManager: WishlistManager = WishlistManager.getInstance();

  aboutToAppear(): void {
    // Simulate loading
    setTimeout(() => {
      this.wishlistItems = this.wishlistManager.getItems();
      this.isLoading = false;
    }, 300);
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

  removeItem(productId: number): void {
    this.wishlistManager.removeItem(productId);
    this.wishlistItems = this.wishlistManager.getItems();
    this.showToast('Removed from favorites');
  }

  build() {
    Column() {
      // Header
      this.wearableHeader('Favorites');

      // Content
      if (this.isLoading) {
        // Loading skeleton
        Column() {
          ForEach([1, 2, 3], (item: number) => {
            Row() {
              Column()
                .width(50)
                .height(50)
                .backgroundColor('#1A1A2E')
                .borderRadius(10)

              Column() {
                Column()
                  .width('70%')
                  .height(12)
                  .backgroundColor('#1A1A2E')
                  .borderRadius(4)
                Column()
                  .width('40%')
                  .height(10)
                  .backgroundColor('#1A1A2E')
                  .borderRadius(4)
                  .margin({ top: 8 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#0D0D0D')
            .borderRadius(12)
            .margin({ bottom: 8 })
          }, (item: string, index: number) => item)
        }
        .padding(8)
        .width('100%')
      } else if (this.wishlistItems.length === 0) {
        // Empty state
        Column() {
          Text('♡')
            .fontSize(48)
            .fontColor('#333333')
          Text('No favorites yet')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 16 })
          Text('Tap the heart icon on products\nto add them to your favorites')
            .fontSize(12)
            .fontColor('#444444')
            .textAlign(TextAlign.Center)
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            ForEach(this.wishlistItems, (item: WishlistItem) => {
              this.wishlistItemCard(item);
            }, (item: WishlistItem) => item.productId.toString())
          }
          .padding(8)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D0D0D')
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
  wishlistItemCard(item: WishlistItem) {
    Row() {
      // Product image placeholder
      Column()
        .width(50)
        .height(50)
        .backgroundColor('#1A1A2E')
        .borderRadius(10)

      Column() {
        Text(item.productTitle)
          .fontSize(12)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(`$` + item.productPrice.toFixed(2))
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4ECDC4')
          .margin({ top: 4 })

        Text(`Added ` + this.formatDateString(item.addedAt))
          .fontSize(9)
          .fontColor('#666666')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })

      Column() {
        // Add to cart button
        Button() {
          Text('+')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width(28)
        .height(28)
        .backgroundColor('#4ECDC4')
        .borderRadius(14)
        .onClick(() => {
          const product = createRawProductFromWishlistItem(item);
          this.onAddToCart(product);
        })

        // Remove button
        Button() {
          Text('✕')
            .fontSize(12)
            .fontColor('#E74C3C')
        }
        .width(28)
        .height(28)
        .backgroundColor('#1A1A2E')
        .borderRadius(14)
        .margin({ top: 6 })
        .onClick(() => {
          this.removeItem(item.productId);
        })
      }
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      const product = createRawProductFromWishlistItem(item);
      this.onProductTap(product);
    })
  }

  private formatDateString(dateString: string): string {
    const date = new Date(dateString);
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24));

    if (diffDays === 0) {
      return 'today';
    }
    if (diffDays === 1) {
      return 'yesterday';
    }
    if (diffDays < 7) {
      return `${diffDays} days ago`;
    }
    return date.toLocaleDateString();
  }
}
