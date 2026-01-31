export interface WearableMenuItem {
  id: string;
  title: string;
  icon: Resource;
  color: string;
  badge?: number;
}

@Component
export struct MainMenuItemCard {
  @Prop item: WearableMenuItem;
  onTap: () => void = () => {};

  build() {
    Column() {
      Stack() {
        Circle().width(50).height(50).fill(this.item.color)
        Image(this.item.icon).width(26).height(26).fillColor(Color.White)
        if (this.item.badge !== undefined && this.item.badge > 0) {
          Text(this.item.badge.toString())
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor('#E74C3C')
            .borderRadius(10)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .position({ x: 35, y: 0 })
        }
      }
      Text(this.item.title).fontSize(12).fontColor(Color.White).margin({ top: 8 })
    }
    .width(80)
    .height(90)
    .padding(8)
    .backgroundColor('#1A1A2E')
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .onClick(() => { this.onTap(); })
  }
}

export function createMenuItems(cartCount: number, wishlistCount: number): WearableMenuItem[] {
  return [
    { id: 'home', title: 'Home', icon: $r('app.media.icon_home'), color: '#FF6B35' } as WearableMenuItem,
    { id: 'search', title: 'Search', icon: $r('app.media.icon_search'), color: '#4ECDC4' } as WearableMenuItem,
    { id: 'voice', title: 'Voice', icon: $r('app.media.icon_voice'), color: '#E74C3C' } as WearableMenuItem,
    { id: 'categories', title: 'Browse', icon: $r('app.media.icon_categories'), color: '#9B59B6' } as WearableMenuItem,
    { id: 'wishlist',
title: 'Favorites',
icon: $r('app.media.icon_favorites'),
color: '#E91E63',
badge: wishlistCount } as WearableMenuItem,
    { id: 'cart',
title: 'Cart',
icon: $r('app.media.icon_cart'),
color: '#3498DB',
badge: cartCount } as WearableMenuItem,
    { id: 'orders', title: 'Orders', icon: $r('app.media.icon_orders'), color: '#27AE60' } as WearableMenuItem,
    { id: 'spinwheel', title: 'Rewards', icon: $r('app.media.icon_rewards'), color: '#F1C40F' } as WearableMenuItem
  ];
}
