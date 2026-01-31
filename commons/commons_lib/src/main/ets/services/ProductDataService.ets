// Service for loading product data from rawfile
import { common } from '@kit.AbilityKit';
import util from '@ohos.util';

// Interface matching the JSON structure from rawfile
export interface RawProduct {
  id: number;
  title: string;
  soldCount: number;
  monthlySalesIncrease: number;
  discountRate: number;
  subCategoryId: string;
  rrp: number;
  price: number;
  hasFreeShipping: boolean;
  hasFastestDelivery: boolean;
  supplierId: string;
  hasEarlySpringSelection: boolean;
  isAboutToBeExhausted: boolean;
  isAlmostSoldOut: boolean;
  imageIndex: number;
  hasValentineDeals: boolean;
  isNewArrival: boolean;
  starScore: number;
  voteCount: number;
  tags?: string[];
  barcode?: string;
}

export interface RawCategory {
  name: string;
}

export interface RawSubcategory {
  name: string;
  categoryId: string;
  filePath: string;
  isHot: number;
}

export interface RawProductImages {
  productId: number;
  images: string[];
}

export class ProductDataService {
  private static instance: ProductDataService;
  private products: RawProduct[] = [];
  private categories: RawCategory[] = [];
  private subcategories: RawSubcategory[] = [];
  private productImages: RawProductImages[] = [];
  private isLoaded: boolean = false;

  private constructor() {}

  static getInstance(): ProductDataService {
    if (!ProductDataService.instance) {
      ProductDataService.instance = new ProductDataService();
    }
    return ProductDataService.instance;
  }

  async loadData(context: common.UIAbilityContext): Promise<void> {
    if (this.isLoaded) {
      return;
    }

    try {
      // Load products from rawfile
      const productsData = await this.loadRawFile(context, 'endpoints/products.json');
      this.products = JSON.parse(productsData) as RawProduct[];

      // Load categories from rawfile
      const categoriesData = await this.loadRawFile(context, 'endpoints/categories.json');
      this.categories = JSON.parse(categoriesData) as RawCategory[];

      // Load subcategories from rawfile
      const subcategoriesData = await this.loadRawFile(context, 'endpoints/subcategories.json');
      this.subcategories = JSON.parse(subcategoriesData) as RawSubcategory[];

      // Load product images from rawfile
      const productImagesData = await this.loadRawFile(context, 'endpoints/productImages.json');
      this.productImages = JSON.parse(productImagesData) as RawProductImages[];

      this.isLoaded = true;
      console.info(`ProductDataService: Loaded ${this.products.length} products, ${this.categories.length} categories, ${this.subcategories.length} subcategories, ${this.productImages.length} product image sets`);
    } catch (error) {
      console.error('ProductDataService: Error loading data', error);
    }
  }

  private async loadRawFile(context: common.UIAbilityContext, fileName: string): Promise<string> {
    try {
      const resourceManager = context.resourceManager;
      const rawFile = await resourceManager.getRawFileContent(fileName);
      const textDecoder = new util.TextDecoder('utf-8');
      return textDecoder.decodeToString(rawFile);
    } catch (error) {
      console.error(`ProductDataService: Failed to load raw file ${fileName}`, error);
      throw new Error(`ProductDataService: Failed to load raw file ${fileName}`);
    }
  }

  getProducts(): RawProduct[] {
    return this.products;
  }

  getCategories(): RawCategory[] {
    return this.categories;
  }

  getSubcategories(): RawSubcategory[] {
    return this.subcategories;
  }

  getSubcategoriesByCategory(categoryName: string): RawSubcategory[] {
    const normalized = this.normalizeLabel(categoryName);
    return this.subcategories.filter(sub => this.normalizeLabel(sub.categoryId) === normalized);
  }

  getProductImages(productId: number): string[] {
    const entry = this.productImages.find(item => item.productId === productId);
    return entry?.images ?? [];
  }

  getProductById(id: number): RawProduct | undefined {
    return this.products.find(p => p.id === id);
  }

  getProductsByCategory(categoryName: string): RawProduct[] {
    const normalized = this.normalizeLabel(categoryName);
    const subcategoryNames = this.getSubcategoriesByCategory(categoryName).map(sub => this.normalizeLabel(sub.name));
    if (subcategoryNames.length > 0) {
      return this.products.filter(p => subcategoryNames.includes(this.normalizeLabel(p.subCategoryId)));
    }
    return this.products.filter(p => this.normalizeLabel(p.subCategoryId) === normalized);
  }

  getDiscountedProducts(): RawProduct[] {
    return this.products.filter(p => p.discountRate > 0);
  }

  getNewArrivals(): RawProduct[] {
    return this.products.filter(p => p.isNewArrival);
  }

  getFreeShippingProducts(): RawProduct[] {
    return this.products.filter(p => p.hasFreeShipping);
  }

  searchProducts(query: string): RawProduct[] {
    const lowerQuery = query.toLowerCase();
    return this.products.filter(p =>
      this.normalizeLabel(p.title).includes(lowerQuery) ||
      this.normalizeLabel(p.subCategoryId).includes(lowerQuery) ||
      this.normalizeLabel(p.supplierId).includes(lowerQuery)
    );
  }

  getTopRatedProducts(minRating: number = 4.0): RawProduct[] {
    return this.products.filter(p => p.starScore >= minRating);
  }

  getBestSellers(limit: number = 10): RawProduct[] {
    return [...this.products]
      .sort((a, b) => b.soldCount - a.soldCount)
      .slice(0, limit);
  }

  private normalizeLabel(value: string): string {
    return value.toLowerCase().replace(/[`']/g, '').trim();
  }
}
