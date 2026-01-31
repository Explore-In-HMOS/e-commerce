import {
  Cart,
  getRawProductImage,
  mapRawProductToProduct,
  RawProduct,
  VoiceCommandCallback,
  VoiceCommandManager,
  VoiceCommandResult,
  VoiceCommandType
} from 'commons_lib';

@Component
export struct WearableSearchPage {
  @Prop products: RawProduct[] = [];
  @Link cart: Cart;
  onBack: () => void = () => {
  };

  onProductTap: (product: RawProduct) => void = () => {
  };

  onAddToCart: (product: RawProduct) => void = () => {
  };

  @State searchQuery: string = '';
  @State searchResults: RawProduct[] = [];
  @State isListening: boolean = false;
  @State voiceInput: string = '';
  private voiceManager: VoiceCommandManager | null = null;

  build() {
    Column() {
      Row() {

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

        Button() {
          Image($r('app.media.icon_voice'))
            .width(18)
            .height(18)
            .fillColor(this.isListening ? '#E74C3C' : Color.White)
        }
        .width(36)
        .height(36)
        .backgroundColor('#1A1A2E')
        .borderRadius(18)
        .margin({ left: 8 })
        .onClick(() => {
          this.toggleVoiceSearch();
        })
      }
      .width('70%')
      .padding(8)
      .justifyContent(FlexAlign.SpaceAround)

      Column() {
        TextInput({ placeholder: 'Search...', text: this.searchQuery })
          .fontSize(13)
          .fontColor(Color.White)
          .placeholderColor('#666666')
          .backgroundColor(Color.Transparent)
          .onChange((value: string) => {
            this.searchQuery = value;
            this.performSearch();
          })
      }
      .height('37vp')
      .padding({ left: 12, right: 12 })
      .backgroundColor('#1A1A2E')
      .borderRadius(18)
      .margin({ left: 8 })

      Stack() {
        Scroll() {
          Column() {
            if (this.searchQuery.length === 0) {
              Column() {
                Text('Search products')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ top: 8 })
              }
              .width('100%')
              .height(150)
              .justifyContent(FlexAlign.Center)
            } else if (this.searchResults.length === 0) {
              Column() {
                Text('No results')
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')
              .height(150)
              .justifyContent(FlexAlign.Center)
            } else {
              Text(this.searchResults.length.toString() + ' results')
                .fontSize(11)
                .fontColor('#666666')
                .width('100%')
                .margin({ bottom: 8 })

              ForEach(this.searchResults, (product: RawProduct) => {
                this.searchResultItem(product);
              }, (product: RawProduct) => product.id.toString())
            }
          }
          .padding(8)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .width('100%')
        .height('100%')

        if (this.isListening) {
          this.voiceOverlay();
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D0D0D')
  }

  performSearch(): void {
    if (this.searchQuery.length < 2) {
      this.searchResults = [];
      return;
    }
    const query = this.searchQuery.toLowerCase();
    this.searchResults = this.products.filter((p: RawProduct) =>
    p.title.toLowerCase().includes(query) ||
    p.subCategoryId.toLowerCase().includes(query)
    ).slice(0, 10);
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

  @Builder
  searchResultItem(product: RawProduct) {
    Row() {
      Image(getRawProductImage(product))
        .width(40)
        .height(40)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      Column() {
        Text(product.title)
          .fontSize(11)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(`$${product.price.toFixed(2)}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4ECDC4')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 8 })

      Button() {
        Text('+')
          .fontSize(14)
          .fontColor(Color.White)
      }
      .width(24)
      .height(24)
      .backgroundColor('#4ECDC4')
      .borderRadius(12)
      .onClick(() => {
        this.cart.addItem(mapRawProductToProduct(product));
        this.showToast('Added to cart');
      })
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#1A1A2E')
    .borderRadius(10)
    .margin({ bottom: 6 })
    .onClick(() => {
      this.onProductTap(product);
    })
  }

  @Builder
  voiceOverlay() {
    Column() {
      Column() {
        LoadingProgress()
          .width(30)
          .height(30)
          .color('#4ECDC4')

        Text('Listening...')
          .fontSize(12)
          .fontColor(Color.White)
          .margin({ top: 8 })

        TextInput({ placeholder: 'Say a command', text: this.voiceInput })
          .fontSize(12)
          .fontColor(Color.White)
          .placeholderColor('#666666')
          .backgroundColor('#1A1A2E')
          .borderRadius(12)
          .width('100%')
          .margin({ top: 10 })
          .onChange((value: string) => {
            this.voiceInput = value;
          })

        Row() {
          Button('Cancel')
            .fontSize(12)
            .fontColor('#666666')
            .backgroundColor('#2D2D2D')
            .borderRadius(16)
            .height(30)
            .layoutWeight(1)
            .onClick(() => {
              this.stopVoiceSearch();
            })

          Button('Use Command')
            .fontSize(12)
            .fontColor('#0D0D0D')
            .backgroundColor('#4ECDC4')
            .borderRadius(16)
            .height(30)
            .layoutWeight(1)
            .margin({ left: 8 })
            .onClick(() => {
              this.applyVoiceCommand();
            })
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .width('85%')
      .padding(14)
      .backgroundColor('#0D0D0D')
      .borderRadius(14)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }

  private initializeVoiceManager(): void {
    if (this.voiceManager) {
      return;
    }
    const callbacks: VoiceCommandCallback = {
      onSearchCommand: (query: string) => {
        this.searchQuery = query;
        this.performSearch();
      },
      onAddToCartCommand: (productName: string) => {
        const match = this.products.find(p => p.title.toLowerCase().includes(productName.toLowerCase()));
        if (match) {
          this.cart.addItem(mapRawProductToProduct(match));
          this.showToast('Added to cart');
        } else {
          this.showToast('No matching product found');
        }
      },
      onCheckOrderCommand: () => {
        this.showToast('Order status: In Transit');
      },
      onReorderCommand: (productName: string) => {
        this.showToast(`Reorder requested for ${productName}`);
      },
      onNavigateCommand: (target: string) => {
        this.showToast(`Navigate to ${target}`);
      }
    };
    this.voiceManager = new VoiceCommandManager(callbacks);
  }

  private toggleVoiceSearch(): void {
    this.initializeVoiceManager();
    if (this.isListening) {
      this.stopVoiceSearch();
      return;
    }
    this.isListening = true;
    this.voiceInput = '';
    this.voiceManager?.startListening();
  }

  private stopVoiceSearch(): void {
    this.isListening = false;
    this.voiceInput = '';
    this.voiceManager?.stopListening();
  }

  private applyVoiceCommand(): void {
    const spokenText = this.voiceInput.trim();
    if (spokenText.length === 0) {
      this.showToast('Please enter a command');
      return;
    }
    const result: VoiceCommandResult = this.voiceManager?.parseCommand(spokenText) ??
      { type: VoiceCommandType.search, query: spokenText, confidence: 0.5 };
    this.voiceManager?.executeCommand(result);
    this.stopVoiceSearch();
  }
}
