import { Cart, ProductDataService, RawProduct, Order } from 'commons_lib';
import { Main } from './Main';
import { ProductDetailPage, Model3DViewerPage } from 'features_product';
import { CheckoutPage, ReorderPage } from 'features_checkout';
import { OrderDetailPage } from 'features_order';
import { ProfileEditPage, SettingsPage } from 'features_profile';
import { VoiceSearchPage } from 'features_search';
import { Product3DView } from './product3d/Product3DView';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct NavigationContainer {
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack();
  @Provide cart: Cart = new Cart();
  @Provide products: RawProduct[] = [];
  @Provide categories: string[] = [];
  @Provide isDataLoaded: boolean = false;
  @Provide selectedProduct: RawProduct | null = null;
  @Provide selectedOrder: Order | null = null;

  @Builder
  routerMap(builderName: string, param: object) {
    if (builderName === 'Main') {
      Main()
    } else if (builderName === 'ProductDetail') {
      ProductDetailPage();
    } else if (builderName === 'Checkout') {
      CheckoutPage();
    } else if (builderName === 'OrderDetail') {
      OrderDetailPage();
    } else if (builderName === 'ProfileEdit') {
      ProfileEditPage();
    } else if (builderName === 'Product3D') {
      Product3DView({
        productId: this.selectedProduct?.id ?? 0,
        productName: this.selectedProduct?.title ?? '',
        onClose: () => {
          this.pageInfos.pop();
        }
      })
    } else if (builderName === 'Settings') {
      SettingsPage();
    } else if (builderName === 'Reorder') {
      ReorderPage();
    } else if (builderName === 'VoiceSearch') {
      VoiceSearchPage();
    } else if (builderName === 'Model3DViewer') {
      Model3DViewerPage();
    }
  }

  async aboutToAppear() {
    // Load data from rawfile
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    const dataService = ProductDataService.getInstance();
    await dataService.loadData(context);

    this.products = dataService.getProducts();
    this.categories = dataService.getCategories().map(c => c.name);
    this.isDataLoaded = true;

    console.info(`NavigationContainer: Loaded ${this.products.length} products`);

    // Navigate to Main after data is loaded
    setTimeout(() => {
      this.pageInfos.pushPathByName('Main', null);
    }, 100);
  }

  build() {
    Navigation(this.pageInfos) {
      // Loading state while data is being fetched
      if (!this.isDataLoaded) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
          Text('Loading...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .mode(NavigationMode.Stack)
    .navDestination(this.routerMap)
    .hideTitleBar(true)
  }
}
