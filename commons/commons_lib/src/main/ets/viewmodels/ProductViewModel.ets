// Product ViewModel with mock data for wearable app
import { Product } from '../models/ProductModel';

export function getRecommendedProducts(): Product[] {
  return [
    new Product(1, 'Wireless Earbuds Pro', 89.99, 149.99, $r('app.media.icon_product'), 4.5, '15K+ sold', 45, 'Electronics', 'Premium wireless earbuds with noise cancellation'),
    new Product(2, 'Smart Fitness Band', 49.99, 79.99, $r('app.media.icon_product'), 4.3, '28K+ sold', 120, 'Electronics', 'Track your fitness with precision'),
    new Product(3, 'Portable Charger', 29.99, 49.99, $r('app.media.icon_product'), 4.7, '53K+ sold', 200, 'Electronics', '10000mAh fast charging power bank'),
    new Product(4, 'Phone Case Premium', 19.99, 34.99, $r('app.media.icon_product'), 4.2, '8K+ sold', 85, 'Accessories', 'Shock-proof premium phone case'),
    new Product(5, 'USB-C Cable 3-Pack', 15.99, 24.99, $r('app.media.icon_product'), 4.6, '42K+ sold', 300, 'Electronics', 'Durable braided charging cables'),
    new Product(6, 'Bluetooth Speaker', 59.99, 99.99, $r('app.media.icon_product'), 4.4, '12K+ sold', 65, 'Electronics', 'Portable speaker with deep bass')
  ];
}

export function getFlashSaleProducts(): Product[] {
  return [
    new Product(7, 'Smart Watch Band', 12.99, 29.99, $r('app.media.icon_product'), 4.1, '5K+ sold', 30, 'Accessories', 'Replacement band for smartwatch'),
    new Product(8, 'Screen Protector 2-Pack', 8.99, 19.99, $r('app.media.icon_product'), 4.5, '67K+ sold', 500, 'Accessories', 'Tempered glass protection')
  ];
}

export function searchProducts(query: string): Product[] {
  const allProducts = [...getRecommendedProducts(), ...getFlashSaleProducts()];
  const lowerQuery = query.toLowerCase();
  return allProducts.filter(p =>
    p.name.toLowerCase().includes(lowerQuery) ||
    p.category.toLowerCase().includes(lowerQuery) ||
    p.description.toLowerCase().includes(lowerQuery)
  );
}

export function getProductById(id: number): Product | undefined {
  const allProducts = [...getRecommendedProducts(), ...getFlashSaleProducts()];
  return allProducts.find(p => p.id === id);
}
