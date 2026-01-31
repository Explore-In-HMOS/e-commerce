// Search Filter model for advanced filtering

export enum SortOption {
  relevance = 'relevance',
  priceLowHigh = 'price_asc',
  priceHighLow = 'price_desc',
  rating = 'rating',
  newest = 'newest',
  bestSelling = 'best_selling'
}

@Observed
export class SearchFilters {
  // Price range
  minPrice: number = 0;
  maxPrice: number = 10000;

  // Rating filter
  minRating: number = 0; // 0 means no filter

  // Category filter
  selectedCategories: string[] = [];

  // Special filters
  freeShippingOnly: boolean = false;
  onSaleOnly: boolean = false;
  newArrivalsOnly: boolean = false;
  inStockOnly: boolean = true;

  // Sort option
  sortBy: SortOption = SortOption.relevance;

  constructor() {}

  reset(): void {
    this.minPrice = 0;
    this.maxPrice = 10000;
    this.minRating = 0;
    this.selectedCategories = [];
    this.freeShippingOnly = false;
    this.onSaleOnly = false;
    this.newArrivalsOnly = false;
    this.inStockOnly = true;
    this.sortBy = SortOption.relevance;
  }

  hasActiveFilters(): boolean {
    return this.minPrice > 0 ||
      this.maxPrice < 10000 ||
      this.minRating > 0 ||
      this.selectedCategories.length > 0 ||
      this.freeShippingOnly ||
      this.onSaleOnly ||
      this.newArrivalsOnly;
  }

  getActiveFilterCount(): number {
    let count = 0;
    if (this.minPrice > 0 || this.maxPrice < 10000) {count++;}
    if (this.minRating > 0) {count++;}
    if (this.selectedCategories.length > 0) {count++;}
    if (this.freeShippingOnly) {count++;}
    if (this.onSaleOnly) {count++;}
    if (this.newArrivalsOnly) {count++;}
    return count;
  }

  clone(): SearchFilters {
    const copy = new SearchFilters();
    copy.minPrice = this.minPrice;
    copy.maxPrice = this.maxPrice;
    copy.minRating = this.minRating;
    copy.selectedCategories = [...this.selectedCategories];
    copy.freeShippingOnly = this.freeShippingOnly;
    copy.onSaleOnly = this.onSaleOnly;
    copy.newArrivalsOnly = this.newArrivalsOnly;
    copy.inStockOnly = this.inStockOnly;
    copy.sortBy = this.sortBy;
    return copy;
  }
}

// Filter chip data for UI
export interface FilterChip {
  id: string;
  label: string;
  type: 'price' | 'rating' | 'category' | 'special';
  value: string | number | boolean;
}

// Sort option display labels
export function getSortLabel(option: SortOption): string {
  switch (option) {
    case SortOption.relevance:
      return 'Relevance';
    case SortOption.priceLowHigh:
      return 'Price: Low to High';
    case SortOption.priceHighLow:
      return 'Price: High to Low';
    case SortOption.rating:
      return 'Top Rated';
    case SortOption.newest:
      return 'Newest';
    case SortOption.bestSelling:
      return 'Best Selling';
    default:
      return 'Relevance';
  }
}
