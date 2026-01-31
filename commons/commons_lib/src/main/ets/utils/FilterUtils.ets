import { RawProduct } from '../services/ProductDataService';
import { FilterState, SortOption } from '../models/FilterState';

export function applyFilters(products: RawProduct[], filterState: FilterState): RawProduct[] {
  let filtered: RawProduct[] = products.slice();

  // Price range filter
  if (filterState.priceRange.min !== undefined) {
    filtered = filtered.filter(p => p.price >= (filterState.priceRange.min as number));
  }
  if (filterState.priceRange.max !== undefined) {
    filtered = filtered.filter(p => p.price <= (filterState.priceRange.max as number));
  }

  // Category filter
  if (filterState.selectedCategories.length > 0) {
    filtered = filtered.filter(p =>
      filterState.selectedCategories.includes(p.subCategoryId)
    );
  }

  // Rating filter
  if (filterState.minRating > 0) {
    filtered = filtered.filter(p => p.starScore >= filterState.minRating);
  }

  // Free shipping filter
  if (filterState.hasFreeShipping) {
    filtered = filtered.filter(p => p.hasFreeShipping);
  }

  // Fastest delivery filter
  if (filterState.hasFastestDelivery) {
    filtered = filtered.filter(p => p.hasFastestDelivery);
  }

  // New arrival filter
  if (filterState.isNewArrival) {
    filtered = filtered.filter(p => p.isNewArrival);
  }

  // Discount filter
  if (filterState.hasDiscount) {
    filtered = filtered.filter(p => p.discountRate > 0);
  }

  // Apply sorting
  filtered = sortProducts(filtered, filterState.sortOption);

  return filtered;
}

export function sortProducts(products: RawProduct[], sortOption: SortOption): RawProduct[] {
  const sorted: RawProduct[] = products.slice();

  switch (sortOption) {
    case SortOption.priceLowToHigh:
      sorted.sort((a, b) => a.price - b.price);
      break;
    case SortOption.priceHighToLow:
      sorted.sort((a, b) => b.price - a.price);
      break;
    case SortOption.rating:
      sorted.sort((a, b) => b.starScore - a.starScore);
      break;
    case SortOption.bestSelling:
      sorted.sort((a, b) => b.soldCount - a.soldCount);
      break;
    case SortOption.newest:
      sorted.sort((a, b) => b.id - a.id);
      break;
    default:
      break;
  }

  return sorted;
}

export function extractUniqueCategories(products: RawProduct[]): string[] {
  const categories = new Set<string>();
  products.forEach(p => {
    if (p.subCategoryId) {
      categories.add(p.subCategoryId);
    }
  });
  return Array.from(categories);
}

export function getCategoryDisplayName(categoryId: string): string {
  if (!categoryId) {
    return '';
  }
  if (!/^\d+$/.test(categoryId)) {
    return categoryId;
  }
  const categoryNames = new Map<string, string>([
    ['1', 'Electronics'],
    ['2', 'Fashion'],
    ['3', 'Home & Living'],
    ['4', 'Sports'],
    ['5', 'Books'],
    ['6', 'Cosmetics'],
    ['7', 'Food'],
    ['8', 'Toys']
  ]);
  return categoryNames.get(categoryId) ?? `Category ${categoryId}`;
}
