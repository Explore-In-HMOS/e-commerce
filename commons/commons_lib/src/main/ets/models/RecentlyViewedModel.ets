// Recently Viewed Products model and manager

export interface RecentlyViewedItem {
  productId: number;
  productTitle: string;
  productPrice: number;
  productImage: string;
  viewedAt: number; // timestamp
}

// Recently Viewed Manager singleton
export class RecentlyViewedManager {
  private static instance: RecentlyViewedManager;
  private items: RecentlyViewedItem[] = [];
  private readonly MAX_ITEMS: number = 20;

  private constructor() {
    this.loadFromStorage();
  }

  static getInstance(): RecentlyViewedManager {
    if (!RecentlyViewedManager.instance) {
      RecentlyViewedManager.instance = new RecentlyViewedManager();
    }
    return RecentlyViewedManager.instance;
  }

  private loadFromStorage(): void {
    // In real app, load from AppStorage/Preferences
    this.items = [];
  }

  private saveToStorage(): void {
    // In real app, save to AppStorage/Preferences
    console.info(`RecentlyViewedManager: Saved ${this.items.length} items`);
  }

  addItem(productId: number, title: string, price: number, image: string): void {
    // Remove if already exists
    this.items = this.items.filter(item => item.productId !== productId);

    // Add to front
    const item: RecentlyViewedItem = {
      productId: productId,
      productTitle: title,
      productPrice: price,
      productImage: image,
      viewedAt: Date.now()
    };

    this.items.unshift(item);

    // Keep only MAX_ITEMS
    if (this.items.length > this.MAX_ITEMS) {
      this.items = this.items.slice(0, this.MAX_ITEMS);
    }

    this.saveToStorage();
  }

  getItems(limit: number = 10): RecentlyViewedItem[] {
    return this.items.slice(0, limit);
  }

  getItemCount(): number {
    return this.items.length;
  }

  clear(): void {
    this.items = [];
    this.saveToStorage();
  }

  removeItem(productId: number): void {
    this.items = this.items.filter(item => item.productId !== productId);
    this.saveToStorage();
  }
}
