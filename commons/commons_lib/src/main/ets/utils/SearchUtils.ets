import { RawProduct } from '../services/ProductDataService';
import { getCategoryDisplayName } from './FilterUtils';

export enum SearchMatchMode {
  and = 'and',
  or = 'or'
}

function normalizeText(value: string): string {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

function tokenizeQuery(query: string): string[] {
  if (!query) {
    return [];
  }
  const normalized = normalizeText(query);
  if (!normalized) {
    return [];
  }
  return normalized.split(' ').filter(token => token.length > 0);
}

function buildSearchableText(product: RawProduct): string {
  // Get category display name for better search matching
  const categoryName = product.subCategoryId ? getCategoryDisplayName(product.subCategoryId) : '';

  const parts: string[] = [
    product.title,
    product.subCategoryId,
    categoryName,
    product.supplierId
  ];

  // Add barcode if available
  if (product.barcode) {
    parts.push(product.barcode);
  }

  // Add tags for search
  if (product.tags && product.tags.length > 0) {
    parts.push(product.tags.join(' '));
  }

  return normalizeText(parts.join(' '));
}

export function fullTextSearch(
  products: RawProduct[],
  query: string,
  mode: SearchMatchMode = SearchMatchMode.and
): RawProduct[] {
  if (!products || products.length === 0) {
    return [];
  }
  const tokens = tokenizeQuery(query);
  if (tokens.length === 0) {
    return [];
  }
  const normalizedQuery = normalizeText(query);
  const minMatches = Math.min(tokens.length, Math.max(1, Math.ceil(tokens.length * 0.6)));

  return products.filter(product => {
    const haystack = buildSearchableText(product);
    if (normalizedQuery && haystack.includes(normalizedQuery)) {
      return true;
    }
    let matchCount = 0;
    for (const token of tokens) {
      if (haystack.includes(token)) {
        matchCount++;
      }
    }
    if (mode === SearchMatchMode.or) {
      return matchCount > 0;
    }
    return matchCount >= minMatches;
  });
}
