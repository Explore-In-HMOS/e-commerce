// Order model for wearable e-commerce app
export enum OrderStatus {
  pending = 'Pending',
  processing = 'Processing',
  shipped = 'Shipped',
  inTransit = 'In Transit',
  outForDelivery = 'Out for Delivery',
  delivered = 'Delivered',
  cancelled = 'Cancelled'
}

export class TrackingStep {
  title: string;
  description: string;
  timestamp: string;
  isCompleted: boolean;
  isCurrent: boolean;

  constructor(
    title: string = '',
    description: string = '',
    timestamp: string = '',
    isCompleted: boolean = false,
    isCurrent: boolean = false
  ) {
    this.title = title;
    this.description = description;
    this.timestamp = timestamp;
    this.isCompleted = isCompleted;
    this.isCurrent = isCurrent;
  }
}

export class OrderItem {
  productId: number;
  productName: string;
  productImage: Resource;
  quantity: number;
  price: number;

  constructor(
    productId: number = 0,
    productName: string = '',
  productImage: Resource = $r('app.media.icon_product'),
    quantity: number = 1,
    price: number = 0
  ) {
    this.productId = productId;
    this.productName = productName;
    this.productImage = productImage;
    this.quantity = quantity;
    this.price = price;
  }
}

@Observed
export class Order {
  id: string;
  orderNumber: string;
  status: OrderStatus;
  items: OrderItem[];
  totalAmount: number;
  orderDate: string;
  estimatedDelivery: string;
  trackingSteps: TrackingStep[];
  shippingAddress: string;

  constructor(
    id: string = '',
    orderNumber: string = '',
    status: OrderStatus = OrderStatus.pending,
    items: OrderItem[] = [],
    totalAmount: number = 0,
    orderDate: string = '',
    estimatedDelivery: string = '',
    trackingSteps: TrackingStep[] = [],
    shippingAddress: string = ''
  ) {
    this.id = id;
    this.orderNumber = orderNumber;
    this.status = status;
    this.items = items;
    this.totalAmount = totalAmount;
    this.orderDate = orderDate;
    this.estimatedDelivery = estimatedDelivery;
    this.trackingSteps = trackingSteps;
    this.shippingAddress = shippingAddress;
  }

  getStatusColor(): string {
    switch (this.status) {
      case OrderStatus.delivered:
        return '#4CAF50';
      case OrderStatus.cancelled:
        return '#F44336';
      case OrderStatus.inTransit:
      case OrderStatus.outForDelivery:
        return '#2196F3';
      default:
        return '#FF9800';
    }
  }

  getItemCount(): number {
    return this.items.reduce((sum, item) => sum + item.quantity, 0);
  }
}

// Order Manager singleton for managing orders
export class OrderManager {
  private static instance: OrderManager;
  private orders: Order[] = [];
  private orderCounter: number = 1000;

  private constructor() {
    this.loadOrdersFromStorage();
  }

  static getInstance(): OrderManager {
    if (!OrderManager.instance) {
      OrderManager.instance = new OrderManager();
    }
    return OrderManager.instance;
  }

  private loadOrdersFromStorage(): void {
    // In a real app, this would load from preferences/database
    // For now, we'll start with empty orders
    this.orders = [];
  }

  private saveOrdersToStorage(): void {
    // In a real app, this would save to preferences/database
    console.info(`OrderManager: Saved ${this.orders.length} orders to storage`);
  }

  createOrder(items: OrderItem[], totalAmount: number, shippingAddress: string): Order {
    this.orderCounter++;
    const now = new Date();
    const orderDate = this.formatDate(now);
    const estimatedDelivery = this.formatDate(new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000));

    const order = new Order(
      `order_${this.orderCounter}`,
      `ORD-${this.orderCounter}`,
      OrderStatus.processing,
      items,
      totalAmount,
      orderDate,
      estimatedDelivery,
      this.createInitialTrackingSteps(orderDate),
      shippingAddress
    );

    this.orders.unshift(order);
    this.saveOrdersToStorage();

    // Simulate order progression
    this.simulateOrderProgression(order);

    return order;
  }

  private createInitialTrackingSteps(orderDate: string): TrackingStep[] {
    return [
      new TrackingStep('Order Placed', 'Your order has been placed', orderDate, true, false),
      new TrackingStep('Processing', 'Order is being processed', '', false, true),
      new TrackingStep('Shipped', 'Order has been shipped', '', false, false),
      new TrackingStep('In Transit', 'Package is on its way', '', false, false),
      new TrackingStep('Delivered', 'Package delivered', '', false, false)
    ];
  }

  private simulateOrderProgression(order: Order): void {
    // Simulate order status changes over time
    setTimeout(() => {
      if (order.status === OrderStatus.processing) {
        order.status = OrderStatus.shipped;
        this.updateTrackingStep(order, 1, false);
        this.updateTrackingStep(order, 2, true);
        this.saveOrdersToStorage();
      }
    }, 10000); // 10 seconds for demo

    setTimeout(() => {
      if (order.status === OrderStatus.shipped) {
        order.status = OrderStatus.inTransit;
        this.updateTrackingStep(order, 2, false);
        this.updateTrackingStep(order, 3, true);
        this.saveOrdersToStorage();
      }
    }, 20000); // 20 seconds for demo
  }

  private updateTrackingStep(order: Order, stepIndex: number, isCurrent: boolean): void {
    if (stepIndex < order.trackingSteps.length) {
      if (isCurrent) {
        order.trackingSteps[stepIndex].isCurrent = true;
        order.trackingSteps[stepIndex].timestamp = this.formatDateTime(new Date());
      } else {
        order.trackingSteps[stepIndex].isCompleted = true;
        order.trackingSteps[stepIndex].isCurrent = false;
      }
    }
  }

  getOrders(): Order[] {
    return this.orders;
  }

  getOrderById(orderId: string): Order | null {
    return this.orders.find(o => o.id === orderId) ?? null;
  }

  getOrderByNumber(orderNumber: string): Order | null {
    return this.orders.find(o => o.orderNumber === orderNumber) ?? null;
  }

  getActiveOrders(): Order[] {
    return this.orders.filter(o =>
      o.status !== OrderStatus.delivered && o.status !== OrderStatus.cancelled
    );
  }

  getPastOrders(): Order[] {
    return this.orders.filter(o =>
      o.status === OrderStatus.delivered || o.status === OrderStatus.cancelled
    );
  }

  getOrderCount(): number {
    return this.orders.length;
  }

  private formatDate(date: Date): string {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return `${months[date.getMonth()]} ${date.getDate()}, ${date.getFullYear()}`;
  }

  private formatDateTime(date: Date): string {
    const hours = date.getHours();
    const minutes = date.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    const displayHours = hours % 12 || 12;
    const displayMinutes = minutes.toString().padStart(2, '0');
    return `${this.formatDate(date)} ${displayHours}:${displayMinutes} ${ampm}`;
  }
}
