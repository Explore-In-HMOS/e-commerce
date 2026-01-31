// Wishlist/Favorites model and manager
import { RawProduct } from '../services/ProductDataService';

export interface WishlistItem {
  productId: number;
  productTitle: string;
  productPrice: number;
  productImage: string;
  addedAt: string;
}

// Helper function to create a RawProduct from WishlistItem
export function createRawProductFromWishlistItem(item: WishlistItem): RawProduct {
  const product: RawProduct = {
    id: item.productId,
    title: item.productTitle,
    price: item.productPrice,
    imageIndex: 1,
    starScore: 4.5,
    soldCount: 0,
    monthlySalesIncrease: 0,
    discountRate: 0,
    subCategoryId: '',
    rrp: item.productPrice,
    hasFreeShipping: false,
    hasFastestDelivery: false,
    supplierId: '',
    hasEarlySpringSelection: false,
    isAboutToBeExhausted: false,
    isAlmostSoldOut: false,
    hasValentineDeals: false,
    isNewArrival: false,
    voteCount: 0
  };
  return product;
}

// Wishlist Manager singleton
export class WishlistManager {
  private static instance: WishlistManager;
  private wishlistItems: WishlistItem[] = [];
  private listeners: (() => void)[] = [];

  private constructor() {
    this.loadFromStorage();
  }

  static getInstance(): WishlistManager {
    if (!WishlistManager.instance) {
      WishlistManager.instance = new WishlistManager();
    }
    return WishlistManager.instance;
  }

  private loadFromStorage(): void {
    // In real app, load from AppStorage/Preferences
    this.wishlistItems = [];
  }

  private saveToStorage(): void {
    // In real app, save to AppStorage/Preferences
    console.info(`WishlistManager: Saved ${this.wishlistItems.length} items`);
    this.notifyListeners();
  }

  addItem(productId: number, title: string, price: number, image: string): void {
    if (this.isInWishlist(productId)) {
      return;
    }

    const item: WishlistItem = {
      productId: productId,
      productTitle: title,
      productPrice: price,
      productImage: image,
      addedAt: new Date().toISOString()
    };

    this.wishlistItems.unshift(item);
    this.saveToStorage();
  }

  removeItem(productId: number): void {
    const index = this.wishlistItems.findIndex(item => item.productId === productId);
    if (index >= 0) {
      this.wishlistItems.splice(index, 1);
      this.saveToStorage();
    }
  }

  toggleItem(productId: number, title: string, price: number, image: string): boolean {
    if (this.isInWishlist(productId)) {
      this.removeItem(productId);
      return false;
    } else {
      this.addItem(productId, title, price, image);
      return true;
    }
  }

  isInWishlist(productId: number): boolean {
    return this.wishlistItems.some(item => item.productId === productId);
  }

  getItems(): WishlistItem[] {
    return this.wishlistItems;
  }

  getItemCount(): number {
    return this.wishlistItems.length;
  }

  clear(): void {
    this.wishlistItems = [];
    this.saveToStorage();
  }

  // Listener pattern for reactive updates
  addListener(callback: () => void): void {
    this.listeners.push(callback);
  }

  removeListener(callback: () => void): void {
    const index = this.listeners.indexOf(callback);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  private notifyListeners(): void {
    this.listeners.forEach(callback => callback());
  }
}
