import {
  Cart,
  ConnectionInfo,
  mapRawProductToProduct,
  MobileConnectionService,
  Order,
  RawProduct,
  RecentlyViewedManager,
  SpinWheelDialog,
  SyncCallback,
  VoiceCommandCallback,
  VoiceCommandManager,
  WishlistManager
} from 'commons_lib';
import vibrator from '@ohos.vibrator';
import { WearableHomePage } from './WearableHomePage';
import { WearableSearchPage } from './WearableSearchPage';
import { WearableCategoriesPage } from './WearableCategoriesPage';
import { WearableCartPage } from './WearableCartPage';
import { WearableOrdersPage } from './WearableOrdersPage';
import { WearableProfilePage } from './WearableProfilePage';
import { WearableWishlistPage } from './WearableWishlistPage';
import { createMenuItems, MainMenuItemCard, WearableMenuItem } from './MainMenuItem';
import { MainVoiceOverlay } from './MainVoiceOverlay';
import { MainConnectionCard } from './MainConnectionCard';
import { MainStatsRow } from './MainStatsRow';

@Component
export struct Main {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;
  @Consume products: RawProduct[];
  @Consume categories: string[];
  @Consume selectedProduct: RawProduct | null;
  @Consume selectedOrder: Order | null;
  @State currentPage: string = 'menu';
  @State menuItems: WearableMenuItem[] = [];
  @State localProducts: RawProduct[] = [];
  @State localCategories: string[] = [];
  @State wishlistCount: number = 0;
  @State connectionInfo: ConnectionInfo | null = null;
  @State isConnecting: boolean = false;
  @State showVoiceOverlay: boolean = false;
  @State voiceInput: string = '';
  @State isVoiceListening: boolean = false;
  private wishlistManager: WishlistManager = WishlistManager.getInstance();
  private recentlyViewedManager: RecentlyViewedManager = RecentlyViewedManager.getInstance();
  private connectionService: MobileConnectionService = MobileConnectionService.getInstance();
  private syncCallback: SyncCallback | null = null;
  private voiceNavManager: VoiceCommandManager | null = null;
  private spinWheelDialogController: CustomDialogController | null = null;
  aboutToAppear(): void {
    this.localProducts = this.products;
    this.localCategories = this.categories;
    this.wishlistCount = this.wishlistManager.getItemCount();
    this.menuItems = createMenuItems(this.cart.getItemCount(), this.wishlistCount);
    this.initializeVoiceNavigation();
    this.initializeMobileConnection();
  }

  aboutToDisappear(): void {
    if (this.syncCallback) {
      this.connectionService.unregisterCallback(this.syncCallback);
    }
  }

  private initializeMobileConnection(): void {
    this.syncCallback = {
      onStatusChange: () => {
        this.connectionInfo = this.connectionService.getConnectionInfo();
      },
      onSyncComplete: () => {
        this.connectionInfo = this.connectionService.getConnectionInfo();
        this.showToast('Sync completed');
      },
      onSyncError: (error: string) => {
        this.showToast(error);
      }
    };
    this.connectionService.registerCallback(this.syncCallback);
    this.connectToPhone();
  }

  private async connectToPhone(): Promise<void> {
    this.isConnecting = true;
    const success = await this.connectionService.simulateConnect('iPhone 15 Pro');
    this.isConnecting = false;
    this.connectionInfo = this.connectionService.getConnectionInfo();
    if (success) {
      this.showToast('Connected to phone');
    }
  }

  private showToast(message: string): void {
    try {
      this.getUIContext()?.getPromptAction()?.showToast({ message });
    } catch (e) {
    }
  }

  private triggerHaptic(): void {
    try {
      vibrator.startVibration({ type: 'time', duration: 50 }, { id: 0, usage: 'touch' });
    } catch (e) {
    }
  }

  private addToCartWithFeedback(product: RawProduct): void {
    this.cart.addItem(mapRawProductToProduct(product));
    this.triggerHaptic();
    this.showToast('Added to cart');
    this.updateMenuBadge('cart', this.cart.getItemCount());
  }

  private toggleWishlistWithFeedback(product: RawProduct): void {
    const isNow = this.wishlistManager.toggleItem(product.id, product.title, product.price, product.id.toString());
    this.triggerHaptic();
    this.wishlistCount = this.wishlistManager.getItemCount();
    this.showToast(isNow ? 'Added to favorites' : 'Removed from favorites');
    this.updateMenuBadge('wishlist', this.wishlistCount);
  }

  private updateMenuBadge(id: string, count: number): void {
    this.menuItems = this.menuItems.map((item: WearableMenuItem) => {
      if (item.id === id) {
        return {
          id: item.id,
          title: item.title,
          icon: item.icon,
          color: item.color,
          badge: count
        } as WearableMenuItem;
      }
      return item;
    });
  }

  private trackRecentlyViewed(product: RawProduct): void {
    this.recentlyViewedManager.addItem(product.id, product.title, product.price, product.id.toString());
  }

  private initializeVoiceNavigation(): void {
    const callbacks: VoiceCommandCallback = {
      onSearchCommand: (query: string) => {
        this.currentPage = 'search';
        this.showToast(`Searching: ${query}`);
      },
      onAddToCartCommand: (name: string) => {
        const match = this.localProducts.find((p: RawProduct) => p.title.toLowerCase().includes(name.toLowerCase()));
        match ? this.addToCartWithFeedback(match) : this.showToast('No matching product');
      },
      onCheckOrderCommand: () => {
        this.currentPage = 'orders';
        this.showToast('Order status: In Transit');
      },
      onReorderCommand: (name: string) => {
        this.showToast(`Reorder: ${name}`);
      },
      onNavigateCommand: (target: string) => {
        this.handleVoiceNavigation(target);
      }
    };
    this.voiceNavManager = new VoiceCommandManager(callbacks);
  }

  private handleVoiceNavigation(target: string): void {
    const t = target.toLowerCase();
    if (t.includes('home')) {
      this.currentPage = 'home';
      this.showToast('Navigating to Home');
    } else if (t.includes('search')) {
      this.currentPage = 'search';
      this.showToast('Navigating to Search');
    } else if (t.includes('cart')) {
      this.currentPage = 'cart';
      this.showToast('Navigating to Cart');
    } else if (t.includes('order')) {
      this.currentPage = 'orders';
      this.showToast('Navigating to Orders');
    } else if (t.includes('categor') || t.includes('browse')) {
      this.currentPage = 'categories';
      this.showToast('Navigating to Categories');
    } else if (t.includes('wishlist') || t.includes('favorite')) {
      this.currentPage = 'wishlist';
      this.showToast('Navigating to Favorites');
    } else if (t.includes('profile')) {
      this.currentPage = 'profile';
      this.showToast('Navigating to Profile');
    } else if (t.includes('reward') || t.includes('spin')) {
      this.openSpinWheel();
    } else {
      this.showToast(`Unknown: ${target}`);
    }
  }

  private openVoiceNavigation(): void {
    this.showVoiceOverlay = true;
    this.voiceInput = '';
    this.isVoiceListening = true;
    this.triggerHaptic();
  }

  private closeVoiceNavigation(): void {
    this.showVoiceOverlay = false;
    this.voiceInput = '';
    this.isVoiceListening = false;
  }

  private applyVoiceCommand(): void {
    const text = this.voiceInput.trim();
    if (!text) {
      this.showToast('Please enter a command');
      return;
    }
    const result = this.voiceNavManager?.parseCommand(text);
    result ? this.voiceNavManager?.executeCommand(result) : this.handleVoiceNavigation(text);
    this.closeVoiceNavigation();
  }

  private openSpinWheel(): void {
    this.triggerHaptic();
    this.spinWheelDialogController = new CustomDialogController({
      builder: SpinWheelDialog({
        onPrizeWon: (prize: string) => {
          this.showToast(`Won: ${prize}`);
        }
      }),
      customStyle: true,
      alignment: DialogAlignment.Center
    });
    this.spinWheelDialogController.open();
  }

  private handleMenuTap(item: WearableMenuItem): void {
    this.triggerHaptic();
    if (item.id === 'voice') {
      this.openVoiceNavigation();
    } else if (item.id === 'spinwheel') {
      this.openSpinWheel();
    } else {
      this.currentPage = item.id;
    }
  }

  private getMenuRows(): WearableMenuItem[][] {
    const rows: WearableMenuItem[][] = [];
    for (let i = 0; i < this.menuItems.length; i += 2) {
      rows.push(i + 1 < this.menuItems.length ? [this.menuItems[i], this.menuItems[i + 1]] : [this.menuItems[i]]);
    }
    return rows;
  }

  build() {
    NavDestination() {
      Stack() {
        if (this.currentPage === 'menu') {
          Stack() {
            this.wearableMainMenu();
            if (this.showVoiceOverlay) {
              MainVoiceOverlay({
                voiceInput: this.voiceInput,
                isListening: this.isVoiceListening,
                onClose: () => {
                  this.closeVoiceNavigation();
                },
                onExecute: () => {
                  this.applyVoiceCommand();
                },
                onQuickNav: (page: string) => {
                  this.voiceInput = `Go to ${page}`;
                  this.applyVoiceCommand();
                }
              })
            }
          }.width('100%').height('100%')
        } else {
          this.pageContent();
        }
      }.width('100%').height('100%')
    }.hideTitleBar(true)
  }

  @Builder
  pageContent() {
    if (this.currentPage === 'home') {
      WearableHomePage({
        products: this.localProducts,
        cart: $cart,
        onBack: () => {
          this.currentPage = 'menu';
        },
        onProductTap: (p: RawProduct) => {
          this.selectedProduct = p;
          this.trackRecentlyViewed(p);
          this.pageInfos.pushPathByName('ProductDetail', null);
        },
        onAddToCart: (p: RawProduct) => {
          this.addToCartWithFeedback(p);
        },
        onToggleWishlist: (p: RawProduct) => {
          this.toggleWishlistWithFeedback(p);
        }
      })
    } else if (this.currentPage === 'search') {
      WearableSearchPage({
        products: this.localProducts,
        cart: $cart,
        onBack: () => {
          this.currentPage = 'menu';
        },
        onProductTap: (p: RawProduct) => {
          this.selectedProduct = p;
          this.trackRecentlyViewed(p);
          this.pageInfos.pushPathByName('ProductDetail', null);
        },
        onAddToCart: (p: RawProduct) => {
          this.addToCartWithFeedback(p);
        }
      })
    } else if (this.currentPage === 'categories') {
      WearableCategoriesPage({
        categories: this.localCategories,
        products: this.localProducts,
        onBack: () => {
          this.currentPage = 'menu';
        },
        onProductTap: (p: RawProduct) => {
          this.selectedProduct = p;
          this.trackRecentlyViewed(p);
          this.pageInfos.pushPathByName('ProductDetail', null);
        },
        onAddToCart: (p: RawProduct) => {
          this.addToCartWithFeedback(p);
        }
      })
    } else if (this.currentPage === 'wishlist') {
      WearableWishlistPage({
        onBack: () => {
          this.currentPage = 'menu';
        },
        onProductTap: (p: RawProduct) => {
          this.selectedProduct = p;
          this.trackRecentlyViewed(p);
          this.pageInfos.pushPathByName('ProductDetail', null);
        },
        onAddToCart: (p: RawProduct) => {
          this.addToCartWithFeedback(p);
        }
      })
    } else if (this.currentPage === 'cart') {
      WearableCartPage({
        cart: $cart,
        onBack: () => {
          this.currentPage = 'menu';
        },
        onCheckout: () => {
          this.pageInfos.pushPathByName('Checkout', null);
        }
      })
    } else if (this.currentPage === 'orders') {
      WearableOrdersPage({
        onBack: () => {
          this.currentPage = 'menu';
        },
        onOrderTap: (o: Order) => {
          this.selectedOrder = o;
          this.pageInfos.pushPathByName('OrderDetail', null);
        }
      })
    } else if (this.currentPage === 'profile') {
      WearableProfilePage({
        onBack: () => {
          this.currentPage = 'menu';
        }
      })
    }
  }

  @Builder
  wearableMainMenu() {
    Column() {
      Row() {
        Text('E-Shop')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        if (this.connectionService.isConnected() && this.connectionInfo) {
          Row() {
            ForEach([1, 2, 3, 4], (bar: number) => {
              Column()
                .width(3)
                .height(4 + bar * 3)
                .borderRadius(1)
                .margin({ left: 1 })
                .backgroundColor(bar <= this.connectionInfo!.signalStrength ? '#4ECDC4' : '#333333')
            }, (item: number) => item.toString())
          }
        } else {
          Column().width(20)
        }
      }
      .width('100%')
      .height(40)
      .padding({ left: 12, right: 12 })
      .justifyContent(FlexAlign.SpaceBetween)
      .backgroundColor('#1A1A2E')

      Scroll() {
        Column() {
          ForEach(this.getMenuRows(), (row: WearableMenuItem[]) => {
            Row() {
              ForEach(row, (item: WearableMenuItem) => {
                MainMenuItemCard({
                  item: item, onTap: () => {
                    this.handleMenuTap(item);
                  }
                })
              }, (item: WearableMenuItem) => item.id)
            }.width('100%').justifyContent(FlexAlign.SpaceEvenly).margin({ bottom: 8 })
          }, (item: string, index: number) => item)

          MainStatsRow({ productCount: this.localProducts.length, cartCount: this.cart.getItemCount() })

          MainConnectionCard({
            connectionInfo: this.connectionInfo,
            isConnecting: this.isConnecting,
            onSync: () => {
              this.connectionService.syncNow();
            },
            onConnect: () => {
              this.connectToPhone();
            }
          })
        }.padding(8)
      }.scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)
    }.width('100%').height('100%').backgroundColor('#0D0D0D')
  }
}
