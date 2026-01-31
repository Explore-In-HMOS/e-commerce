import { AppConstants, Cart, Product, searchProducts } from 'commons_lib';
import { IndexProductCard } from './IndexProductCard';

@Component
export struct IndexSearchPage {
  @Link cart: Cart;
  @State searchQuery: string = '';
  @State searchResults: Product[] = [];
  @State recentSearches: string[] = ['Earbuds', 'Charger', 'Cable'];
  @State isListening: boolean = false;

  build() {
    Column() {
      Row() {
        Row() {
          Image($r('app.media.icon_search')).width(20).height(20).fillColor(AppConstants.TEXT_SECONDARY)
          TextInput({ placeholder: 'Search products...', text: this.searchQuery })
            .fontSize(14).fontColor(AppConstants.TEXT_PRIMARY).placeholderColor(AppConstants.TEXT_SECONDARY)
            .backgroundColor(Color.Transparent).layoutWeight(1)
            .onChange((value: string) => { this.searchQuery = value; this.performSearch(); })
        }
        .layoutWeight(1).height(36).padding({ left: 8, right: 8 })
        .backgroundColor(AppConstants.SURFACE_COLOR).borderRadius(18)

        Button() {
          Image($r('app.media.icon_voice')).width(20).height(20)
            .fillColor(this.isListening ? AppConstants.ERROR_COLOR : AppConstants.TEXT_PRIMARY)
        }
        .width(36).height(36).borderRadius(18).margin({ left: 8 })
        .backgroundColor(this.isListening ? '#3D3D3D' : AppConstants.SURFACE_COLOR)
        .onClick(() => { this.isListening = !this.isListening; })
      }
      .width('100%').padding(8)

      Scroll() {
        Column() {
          if (this.searchQuery.length === 0) {
            Text('Recent Searches')
              .fontSize(14).fontColor(AppConstants.TEXT_PRIMARY).width('100%').margin({ bottom: 8 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.recentSearches, (search: string) => {
                Text(search)
                  .fontSize(12).fontColor(AppConstants.TEXT_SECONDARY)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(AppConstants.SURFACE_COLOR).borderRadius(16)
                  .margin({ right: 8, bottom: 8 })
                  .onClick(() => { this.searchQuery = search; this.performSearch(); })
              }, (item: string) => item)
            }.width('100%')
          } else {
            ForEach(this.searchResults, (product: Product) => {
              IndexProductCard({ product: product, cart: this.cart })
            }, (item: Product) => item.id.toString())

            if (this.searchResults.length === 0) {
              Column() {
                Text('No results found').fontSize(14).fontColor(AppConstants.TEXT_SECONDARY).margin({ top: 40 })
              }.width('100%')
            }
          }
        }.padding(8)
      }
      .scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).layoutWeight(1)
    }
    .width('100%').height('100%')
  }

  performSearch(): void {
    this.searchResults = searchProducts(this.searchQuery);
  }
}
