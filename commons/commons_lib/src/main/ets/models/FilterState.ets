export enum SortOption {
  none = 'none',
  priceLowToHigh = 'price_low',
  priceHighToLow = 'price_high',
  rating = 'rating',
  bestSelling = 'best_selling',
  newest = 'newest'
}

export interface PriceRange {
  min: number | undefined;
  max: number | undefined;
}

@Observed
export class FilterState {
  priceRange: PriceRange = { min: undefined, max: undefined };
  selectedCategories: string[] = [];
  minRating: number = 0;
  hasFreeShipping: boolean = false;
  hasFastestDelivery: boolean = false;
  isNewArrival: boolean = false;
  hasDiscount: boolean = false;
  sortOption: SortOption = SortOption.none;

  hasActiveFilters(): boolean {
    return (
      this.priceRange.min !== undefined ||
      this.priceRange.max !== undefined ||
      this.selectedCategories.length > 0 ||
      this.minRating > 0 ||
      this.hasFreeShipping ||
      this.hasFastestDelivery ||
      this.isNewArrival ||
      this.hasDiscount ||
      this.sortOption !== SortOption.none
    );
  }

  getActiveFilterCount(): number {
    let count = 0;
    if (this.priceRange.min !== undefined || this.priceRange.max !== undefined) {count++;}
    if (this.selectedCategories.length > 0) {count++;}
    if (this.minRating > 0) {count++;}
    if (this.hasFreeShipping) {count++;}
    if (this.hasFastestDelivery) {count++;}
    if (this.isNewArrival) {count++;}
    if (this.hasDiscount) {count++;}
    if (this.sortOption !== SortOption.none) {count++;}
    return count;
  }

  reset(): void {
    this.priceRange = { min: undefined, max: undefined };
    this.selectedCategories = [];
    this.minRating = 0;
    this.hasFreeShipping = false;
    this.hasFastestDelivery = false;
    this.isNewArrival = false;
    this.hasDiscount = false;
    this.sortOption = SortOption.none;
  }

  copyFrom(other: FilterState): void {
    this.priceRange = { min: other.priceRange.min, max: other.priceRange.max };
    this.selectedCategories = other.selectedCategories.slice();
    this.minRating = other.minRating;
    this.hasFreeShipping = other.hasFreeShipping;
    this.hasFastestDelivery = other.hasFastestDelivery;
    this.isNewArrival = other.isNewArrival;
    this.hasDiscount = other.hasDiscount;
    this.sortOption = other.sortOption;
  }
}
