import { Product } from '../models/ProductModel';
import { RawProduct } from '../services/ProductDataService';

export function getRawProductImage(product: RawProduct): Resource {
  const imageNumber = Math.max(1, product.imageIndex + 1);
  return $rawfile(`images/products/${product.id}/${imageNumber}.png`);
}

export function mapRawProductToProduct(product: RawProduct): Product {
  const stock = product.isAlmostSoldOut ? 2 : (product.isAboutToBeExhausted ? 5 : 20);
  const originalPrice = product.rrp > 0 ? product.rrp : product.price;
  return new Product(
    product.id,
    product.title,
    product.price,
    originalPrice,
    getRawProductImage(product),
    product.starScore,
    `${product.soldCount} sold`,
    stock,
    product.subCategoryId,
    `Sold by ${product.supplierId}`
  );
}
