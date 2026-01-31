import { FilterState, SortOption } from '../models/FilterState';
import { AppConstants } from '../constants/AppConstants';

interface SortOptionItem {
  key: SortOption;
  label: string;
}

@CustomDialog
export struct FilterDialog {
  controller?: CustomDialogController;
  @Link filterState: FilterState;
  @Prop availableCategories: string[] = [];
  onApply: () => void = () => {};

  @State tempMinPrice: number | undefined = undefined;
  @State tempMaxPrice: number | undefined = undefined;
  @State tempSelectedCategories: string[] = [];
  @State tempMinRating: number = 0;
  @State tempHasFreeShipping: boolean = false;
  @State tempHasFastestDelivery: boolean = false;
  @State tempIsNewArrival: boolean = false;
  @State tempHasDiscount: boolean = false;
  @State tempSortOption: SortOption = SortOption.none;

  aboutToAppear() {
    this.tempMinPrice = this.filterState.priceRange.min;
    this.tempMaxPrice = this.filterState.priceRange.max;
    this.tempSelectedCategories = this.filterState.selectedCategories.slice();
    this.tempMinRating = this.filterState.minRating;
    this.tempHasFreeShipping = this.filterState.hasFreeShipping;
    this.tempHasFastestDelivery = this.filterState.hasFastestDelivery;
    this.tempIsNewArrival = this.filterState.isNewArrival;
    this.tempHasDiscount = this.filterState.hasDiscount;
    this.tempSortOption = this.filterState.sortOption;
  }

  applyFilters() {
    this.filterState.priceRange = { min: this.tempMinPrice, max: this.tempMaxPrice };
    this.filterState.selectedCategories = this.tempSelectedCategories.slice();
    this.filterState.minRating = this.tempMinRating;
    this.filterState.hasFreeShipping = this.tempHasFreeShipping;
    this.filterState.hasFastestDelivery = this.tempHasFastestDelivery;
    this.filterState.isNewArrival = this.tempIsNewArrival;
    this.filterState.hasDiscount = this.tempHasDiscount;
    this.filterState.sortOption = this.tempSortOption;
    this.onApply();
    this.controller?.close();
  }

  resetFilters() {
    this.tempMinPrice = undefined;
    this.tempMaxPrice = undefined;
    this.tempSelectedCategories = [];
    this.tempMinRating = 0;
    this.tempHasFreeShipping = false;
    this.tempHasFastestDelivery = false;
    this.tempIsNewArrival = false;
    this.tempHasDiscount = false;
    this.tempSortOption = SortOption.none;
  }

  toggleCategory(category: string): void {
    const index = this.tempSelectedCategories.indexOf(category);
    if (index >= 0) {
      this.tempSelectedCategories.splice(index, 1);
    } else {
      this.tempSelectedCategories.push(category);
    }
    this.tempSelectedCategories = this.tempSelectedCategories.slice();
  }

  getSortOptions(): SortOptionItem[] {
    return [
      { key: SortOption.none, label: 'Default' },
      { key: SortOption.priceLowToHigh, label: 'Price: Low' },
      { key: SortOption.priceHighToLow, label: 'Price: High' },
      { key: SortOption.rating, label: 'Rating' },
      { key: SortOption.bestSelling, label: 'Best Selling' },
      { key: SortOption.newest, label: 'Newest' }
    ];
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('Filters')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)

        Blank()

        Button() {
          Text('X')
            .fontSize(14)
            .fontColor('#888888')
        }
        .width(32)
        .height(32)
        .backgroundColor('#1A1A2E')
        .borderRadius(16)
        .onClick(() => {
          this.controller?.close();
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })

      Scroll() {
        Column() {
          // Price Range
          Column() {
            Text('Price Range')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .margin({ bottom: 8 })

            Row({ space: 12 }) {
              TextInput({ placeholder: 'Min', text: this.tempMinPrice?.toString() ?? '' })
                .type(InputType.Number)
                .height(40)
                .layoutWeight(1)
                .backgroundColor('#1A1A2E')
                .fontColor(Color.White)
                .placeholderColor('#666666')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.tempMinPrice = value ? Number(value) : undefined;
                })

              Text('-')
                .fontColor('#888888')

              TextInput({ placeholder: 'Max', text: this.tempMaxPrice?.toString() ?? '' })
                .type(InputType.Number)
                .height(40)
                .layoutWeight(1)
                .backgroundColor('#1A1A2E')
                .fontColor(Color.White)
                .placeholderColor('#666666')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.tempMaxPrice = value ? Number(value) : undefined;
                })
            }
          }
          .width('100%')
          .margin({ bottom: 16 })

          // Categories
          if (this.availableCategories.length > 0) {
            Column() {
              Text('Categories')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(Color.White)
                .margin({ bottom: 8 })

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.availableCategories, (category: string) => {
                  Button(category)
                    .fontSize(11)
                    .fontColor(this.tempSelectedCategories.includes(category) ? '#0D0D0D' : Color.White)
                    .backgroundColor(this.tempSelectedCategories.includes(category) ? AppConstants.PRIMARY_COLOR : '#1A1A2E')
                    .borderRadius(14)
                    .height(28)
                    .margin({ right: 6, bottom: 6 })
                    .onClick(() => {
                      this.toggleCategory(category);
                    })
                }, (item: string, index: number) => item)
              }
            }
            .width('100%')
            .margin({ bottom: 16 })
          }

          // Rating
          Column() {
            Text('Minimum Rating')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .margin({ bottom: 8 })

            Row({ space: 8 }) {
              ForEach([1, 2, 3, 4, 5], (star: number) => {
                Button(star.toString() + '+')
                  .fontSize(12)
                  .fontColor(this.tempMinRating === star ? '#0D0D0D' : Color.White)
                  .backgroundColor(this.tempMinRating === star ? '#F1C40F' : '#1A1A2E')
                  .borderRadius(14)
                  .height(32)
                  .layoutWeight(1)
                  .onClick(() => {
                    this.tempMinRating = this.tempMinRating === star ? 0 : star;
                  })
              }, (item: string, index: number) => item)
            }
          }
          .width('100%')
          .margin({ bottom: 16 })

          // Toggle Options
          Column() {
            Text('Options')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .margin({ bottom: 8 })

            this.toggleRow('Free Shipping', this.tempHasFreeShipping, (value: boolean) => {
              this.tempHasFreeShipping = value;
            });
            this.toggleRow('Fast Delivery', this.tempHasFastestDelivery, (value: boolean) => {
              this.tempHasFastestDelivery = value;
            });
            this.toggleRow('New Arrivals', this.tempIsNewArrival, (value: boolean) => {
              this.tempIsNewArrival = value;
            });
            this.toggleRow('On Sale', this.tempHasDiscount, (value: boolean) => {
              this.tempHasDiscount = value;
            });
          }
          .width('100%')
          .margin({ bottom: 16 })

          // Sort Options
          Column() {
            Text('Sort By')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .margin({ bottom: 8 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.getSortOptions(), (item: SortOptionItem) => {
                Button(item.label)
                  .fontSize(10)
                  .fontColor(this.tempSortOption === item.key ? '#0D0D0D' : Color.White)
                  .backgroundColor(this.tempSortOption === item.key ? AppConstants.PRIMARY_COLOR : '#1A1A2E')
                  .borderRadius(14)
                  .height(28)
                  .margin({ right: 6, bottom: 6 })
                  .onClick(() => {
                    this.tempSortOption = item.key;
                  })
              }, (item: string, index: number) => item)
            }
          }
          .width('100%')
        }
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // Action Buttons
      Row({ space: 12 }) {
        Button('Reset')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#1A1A2E')
          .fontColor(Color.White)
          .borderRadius(22)
          .onClick(() => {
            this.resetFilters();
          })

        Button('Apply')
          .layoutWeight(1)
          .height(44)
          .backgroundColor(AppConstants.PRIMARY_COLOR)
          .fontColor('#0D0D0D')
          .borderRadius(22)
          .onClick(() => {
            this.applyFilters();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
    }
    .width('100%')
    .height('80%')
    .backgroundColor('#0D0D0D')
    .borderRadius({ topLeft: 20, topRight: 20 })
  }

  @Builder
  toggleRow(label: string, value: boolean, onChange: (value: boolean) => void) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(Color.White)
        .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .selectedColor(AppConstants.PRIMARY_COLOR)
        .onChange((isOn: boolean) => {
          onChange(isOn);
        })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }
}
