// Category model for wearable e-commerce app
export class Category {
  id: number;
  name: string;
  icon: Resource;
  productCount: number;

  constructor(
    id: number = 0,
    name: string = '',
  icon: Resource = $r('app.media.icon_category'),
    productCount: number = 0
  ) {
    this.id = id;
    this.name = name;
    this.icon = icon;
    this.productCount = productCount;
  }
}
