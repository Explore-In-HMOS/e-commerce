import { AppConstants, Cart } from 'commons_lib';
import { IndexHomePage } from './IndexHomePage';
import { IndexSearchPage } from './IndexSearchPage';
import { IndexCategoriesPage } from './IndexCategoriesPage';
import { IndexCartPage } from './IndexCartPage';
import { IndexAccountPage } from './IndexAccountPage';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State @Watch('onCartChange') cart: Cart = new Cart();
  cartBadgeCount: number = 0;
  private tabController: TabsController = new TabsController();

  onCartChange(): void {
    this.cartBadgeCount = this.cart.getItemCount();
  }

  @Builder
  tabBuilder(title: string, targetIndex: number, icon: Resource) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === targetIndex ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)

      Text(title)
        .fontSize(10)
        .fontColor(this.currentIndex === targetIndex ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)
        .margin({ top: 2 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = targetIndex;
      this.tabController.changeIndex(targetIndex);
    })
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
        TabContent() {
          IndexHomePage({ cart: this.cart })
        }
        .tabBar(this.tabBuilder('Home', 0, $r('app.media.icon_home')))

        TabContent() {
          IndexSearchPage({ cart: this.cart })
        }
        .tabBar(this.tabBuilder('Search', 1, $r('app.media.icon_search')))

        TabContent() {
          IndexCategoriesPage({ cart: this.cart })
        }
        .tabBar(this.tabBuilder('Categories', 2, $r('app.media.icon_categories')))

        TabContent() {
          IndexCartPage({ cart: this.cart })
        }
        .tabBar(this.tabBuilder('Cart', 3, $r('app.media.icon_cart')))

        TabContent() {
          IndexAccountPage()
        }
        .tabBar(this.tabBuilder('Account', 4, $r('app.media.icon_account')))
      }
      .scrollable(false)
      .barWidth('100%')
      .barHeight(50)
      .barBackgroundColor(AppConstants.SURFACE_COLOR)
      .onAnimationStart((_index: number, targetIndex: number) => {
        this.currentIndex = targetIndex;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }
}
