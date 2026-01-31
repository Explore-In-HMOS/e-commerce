import { speechRecognizer } from '@kit.CoreSpeechKit';
import {
  AppConstants,
  Cart,
  fullTextSearch,
  ProductDataService,
  RawProduct,
  SearchMatchMode
} from 'commons_lib';
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { AudioCaptureManager } from './AudioCaptureManager';
import { AsrEngineManager } from './AsrEngineManager';
import { VoiceSearchResultItem } from './VoiceSearchResultItem';

@Component
export struct VoiceSearchPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;
  @Consume selectedProduct: RawProduct | null;
  @State isListening: boolean = false;
  @State recognizedText: string = '';
  @State searchResults: RawProduct[] = [];
  @State hasSearched: boolean = false;
  @State errorMessage: string = '';
  @State infoMessage: string = '';
  @State permissionGranted: boolean = false;
  @State engineReady: boolean = false;
  @State statusMessage: string = 'Initializing...';
  private audioManager: AudioCaptureManager = new AudioCaptureManager();
  private asrManager: AsrEngineManager = new AsrEngineManager();
  private readonly waveHeights: number[] = [12, 18, 24, 18, 12];
  private dataService: ProductDataService = ProductDataService.getInstance();

  async aboutToAppear() {
    await this.checkPermission();
    if (this.permissionGranted) {
      this.engineReady = true;
      this.statusMessage = '';
    }
  }

  async aboutToDisappear() {
    if (this.isListening) {
      await this.stopListening();
    }
    this.asrManager.shutdown();
  }

  private showToast(message: string): void {
    try {
      this.getUIContext()?.getPromptAction()?.showToast({ message });
    } catch (error) {
      console.warn('Toast failed', error);
    }
  }

  async checkPermission() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const atManager = abilityAccessCtrl.createAtManager();
      const permissions: Permissions[] = ['ohos.permission.MICROPHONE'];
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      this.permissionGranted = result.authResults.every(r => r === 0);
      if (!this.permissionGranted) {
        this.errorMessage = 'Microphone permission is required for voice search';
      }
    } catch (err) {
      console.error(`Permission check failed: ` + JSON.stringify(err));
      this.errorMessage = 'Failed to check permissions';
    }
  }

  async startListening() {
    if (!this.permissionGranted) {
      await this.checkPermission();
      if (!this.permissionGranted) {
        return;
      }
    }

    this.isListening = true;
    this.recognizedText = '';
    this.searchResults = [];
    this.hasSearched = false;
    this.errorMessage = '';
    this.infoMessage = '';
    this.statusMessage = 'Preparing...';

    try {
      const engineCreated = await this.asrManager.createEngine();
      if (!engineCreated) {
        this.errorMessage = 'Speech engine not available';
        this.isListening = false;
        this.statusMessage = '';
        return;
      }

      await this.sleep(500);
      this.statusMessage = '';

      const listener: speechRecognizer.RecognitionListener = {
        onStart: () => {
          this.recognizedText = '';
        },
        onEvent: () => {
        },
        onResult: (_: string, result: speechRecognizer.SpeechRecognitionResult) => {
          this.recognizedText = result.result;
          if (result.isFinal && result.result) {
            this.stopListening();
            this.searchProducts();
          }
        },
        onComplete: () => {
          this.isListening = false;
        },
        onError: (param1: string, param2: number, errorMessage: string) => {
          console.error(`ASR error: ` + errorMessage);
          this.errorMessage = 'Voice recognition failed. Please try again.';
          this.stopListening();
        }
      };

      this.asrManager.setListener(listener);
      this.asrManager.startListening();
      await this.audioManager.init();

      setTimeout(() => {
        if (this.isListening) {
          this.stopListening();
        }
      }, 15000);

      const started = await this.audioManager.startCapture(
        this.asrManager.getSessionId(),
        (sessionId, data) => this.asrManager.writeAudio(sessionId, data)
      );

      if (!started) {
        this.errorMessage = 'Microphone not ready';
        this.isListening = false;
      }
    } catch (err) {
      console.error(`Start listening failed: ` + JSON.stringify(err));
      this.isListening = false;
      this.errorMessage = 'Voice recognition unavailable. Please try again.';
      await this.audioManager.cleanup();
    }
  }

  async stopListening() {
    if (!this.isListening) {
      return;
    }

    this.isListening = false;
    this.audioManager.stopCapture();
    await this.audioManager.cleanup();
    this.asrManager.finish();

    if (this.recognizedText) {
      this.searchProducts();
    } else {
      this.infoMessage = 'Listening canceled';
    }
  }

  private sleep(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }

  searchProducts() {
    if (!this.recognizedText.trim()) {
      return;
    }
    this.hasSearched = true;
    this.infoMessage = '';
    const allProducts = this.dataService.getProducts();
    this.searchResults = fullTextSearch(allProducts, this.recognizedText.trim(), SearchMatchMode.or);
  }

  build() {
    NavDestination() {
      Column() {
        this.headerBuilder();
        this.voiceInputBuilder();

        if (this.hasSearched) {
          this.searchResultsBuilder();
        } else {
          this.tipsBuilder();
        }
      }
      .height('100%')
      .width('100%')
      .backgroundColor('#0D0D0D')
    }
    .hideTitleBar(true)
  }

  @Builder
  headerBuilder() {
    Row() {
      Button() {
        Text('<').fontSize(18).fontColor(Color.White)
      }
      .width(36)
      .height(36)
      .backgroundColor('#1A1A2E')
      .borderRadius(18)
      .onClick(() => {
        this.pageInfos.pop();
      })

      Text('Voice Search')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Column().width(36)
    }
    .width('100%')
    .padding({
      left: 12,
      right: 12,
      top: 8,
      bottom: 8
    })
    .backgroundColor('#0D0D0D')
  }

  @Builder
  voiceInputBuilder() {
    Column() {
      if (!this.permissionGranted) {
        this.permissionRequestBuilder();
      }

      Column() {
        Image($r('app.media.icon_voice'))
          .width(48)
          .height(48)
          .fillColor(this.isListening ? '#E74C3C' : AppConstants.PRIMARY_COLOR)
      }
      .width(100)
      .height(100)
      .borderRadius(50)
      .backgroundColor(this.isListening ? '#2D1A1A' : '#1A2E2D')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        if (!this.isListening && this.permissionGranted && this.engineReady) {
          this.startListening();
        }
      })
      .opacity((this.permissionGranted && this.engineReady) ? 1 : 0.5)
      .scale({ x: this.isListening ? 1.1 : 1, y: this.isListening ? 1.1 : 1 })
      .animation({ duration: 1000, iterations: this.isListening ? -1 : 1, curve: Curve.EaseInOut })

      Text(this.statusMessage ? this.statusMessage :
        (this.isListening ? 'Listening...' : (this.engineReady ? 'Tap to speak' : 'Initializing...')))
        .fontSize(14)
        .fontColor(this.isListening ? '#E74C3C' : '#888888')
        .margin({ top: 16 })

      if (this.isListening) {
        this.waveAnimationBuilder();
      }

      if (this.recognizedText) {
        this.recognizedTextBuilder();
      }

      if (this.errorMessage) {
        Text(this.errorMessage).fontSize(12).fontColor('#E74C3C').margin({ top: 12 })
      }

      if (this.infoMessage) {
        Text(this.infoMessage).fontSize(11).fontColor('#888888').margin({ top: 12 })
      }

      if (this.isListening) {
        Button('Stop')
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#E74C3C')
          .borderRadius(20)
          .height(36)
          .margin({ top: 16 })
          .onClick(() => {
            this.stopListening();
          })
      }
    }
    .width('100%')
    .padding(24)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  permissionRequestBuilder() {
    Column() {
      Text('Microphone permission needed')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)

      Text('Allow access to use voice search')
        .fontSize(12)
        .fontColor('#888888')
        .margin({ top: 6 })

      Button('Grant Permission')
        .fontSize(12)
        .fontColor('#0D0D0D')
        .backgroundColor(AppConstants.PRIMARY_COLOR)
        .borderRadius(20)
        .height(36)
        .margin({ top: 16 })
        .onClick(() => {
          this.checkPermission();
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ bottom: 20 })
  }

  @Builder
  waveAnimationBuilder() {
    Row({ space: 4 }) {
      ForEach(this.waveHeights, (height: number, index: number) => {
        Column().width(4).height(height).borderRadius(2)
          .backgroundColor(index % 2 === 0 ? AppConstants.PRIMARY_COLOR : '#27AE60')
      }, (item: string, index: number) => item)
    }.margin({ top: 16 })
  }

  @Builder
  recognizedTextBuilder() {
    Column() {
      Text('You said:').fontSize(11).fontColor('#666666')
      Text(this.recognizedText).fontSize(14).fontWeight(FontWeight.Medium).fontColor(Color.White).margin({ top: 4 })
    }
    .margin({ top: 20 })
    .padding(12)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .width('90%')
  }

  @Builder
  searchResultsBuilder() {
    Column() {
      Row() {
        Text(`Results for ${this.recognizedText}`)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)

        Blank()

        Text(`${this.searchResults.length} items`)
          .fontSize(11)
          .fontColor('#888888')
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })

      if (this.searchResults.length > 0) {
        Scroll() {
          Column() {
            ForEach(this.searchResults, (product: RawProduct) => {
              VoiceSearchResultItem({
                product: product,
                onAddToCart: () => {
                  this.showToast('Added to cart');
                }
              })
            }, (product: RawProduct) => product.id.toString())
          }
          .padding({ left: 12, right: 12 })
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .width('100%')
        .layoutWeight(1)
      } else {
        Column() {
          Text('No products found').fontSize(14).fontColor('#888888')
          Text('Try saying something like "earbuds" or "charger"')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ top: 8 })
        }
        .padding(24)
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  tipsBuilder() {
    Column() {
      Text('Try saying:').fontSize(12).fontColor('#888888').margin({ bottom: 12 })
      ForEach(['Find me earbuds', 'Show chargers', 'Search for cables'], (tip: string) => {
        Text(tip).fontSize(12).fontColor('#666666').padding(8).margin({ top: 4 })
      }, (item: string) => item)
    }.margin({ top: 24 })
  }
}
