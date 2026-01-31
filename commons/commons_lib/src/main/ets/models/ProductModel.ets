// Product model for wearable e-commerce app
@Observed
export class Product {
  id: number;
  name: string;
  price: number;
  originalPrice: number;
  image: Resource;
  rating: number;
  soldCount: string;
  stock: number;
  category: string;
  description: string;

  constructor(
    id: number = 0,
    name: string = '',
    price: number = 0,
    originalPrice: number = 0,
  image: Resource = $r('app.media.icon_product'),
    rating: number = 0,
    soldCount: string = '',
    stock: number = 0,
    category: string = '',
    description: string = ''
  ) {
    this.id = id;
    this.name = name;
    this.price = price;
    this.originalPrice = originalPrice;
    this.image = image;
    this.rating = rating;
    this.soldCount = soldCount;
    this.stock = stock;
    this.category = category;
    this.description = description;
  }

  getDiscountPercentage(): number {
    if (this.originalPrice > 0) {
      return Math.round((1 - this.price / this.originalPrice) * 100);
    }
    return 0;
  }

  isInStock(): boolean {
    return this.stock > 0;
  }

  isLowStock(): boolean {
    return this.stock > 0 && this.stock <= 5;
  }
}
