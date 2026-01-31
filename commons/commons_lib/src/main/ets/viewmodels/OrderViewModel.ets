// Order ViewModel with mock data for wearable app
import { Order, OrderStatus, OrderItem, TrackingStep } from '../models/OrderModel';

export function getActiveOrders(): Order[] {
  return [
    new Order(
      '1',
      'ORD-2024-001',
      OrderStatus.inTransit,
      [
        new OrderItem(1, 'Wireless Earbuds Pro', $r('app.media.icon_product'), 1, 89.99),
        new OrderItem(3, 'Portable Charger', $r('app.media.icon_product'), 2, 29.99)
      ],
      149.97,
      '2024-01-15',
      'Jan 20, 2024',
      [
        new TrackingStep('Order Placed', 'Your order has been placed', 'Jan 15, 10:30 AM', true, false),
        new TrackingStep('Processing', 'Order is being prepared', 'Jan 15, 2:00 PM', true, false),
        new TrackingStep('Shipped', 'Package handed to carrier', 'Jan 16, 9:00 AM', true, false),
        new TrackingStep('In Transit', 'On the way to destination', 'Jan 17, 11:00 AM', true, true),
        new TrackingStep('Out for Delivery', 'With delivery agent', '', false, false),
        new TrackingStep('Delivered', 'Package delivered', '', false, false)
      ],
      '123 Main Street, City'
    ),
    new Order(
      '2',
      'ORD-2024-002',
      OrderStatus.processing,
      [
        new OrderItem(6, 'Bluetooth Speaker', $r('app.media.icon_product'), 1, 59.99)
      ],
      59.99,
      '2024-01-18',
      'Jan 25, 2024',
      [
        new TrackingStep('Order Placed', 'Your order has been placed', 'Jan 18, 3:00 PM', true, false),
        new TrackingStep('Processing', 'Order is being prepared', 'Jan 18, 5:00 PM', true, true),
        new TrackingStep('Shipped', 'Package handed to carrier', '', false, false),
        new TrackingStep('In Transit', 'On the way to destination', '', false, false),
        new TrackingStep('Delivered', 'Package delivered', '', false, false)
      ],
      '123 Main Street, City'
    )
  ];
}

export function getPastOrders(): Order[] {
  return [
    new Order(
      '3',
      'ORD-2023-099',
      OrderStatus.delivered,
      [
        new OrderItem(2, 'Smart Fitness Band', $r('app.media.icon_product'), 1, 49.99)
      ],
      49.99,
      '2023-12-20',
      'Dec 25, 2023',
      [],
      '123 Main Street, City'
    ),
    new Order(
      '4',
      'ORD-2023-085',
      OrderStatus.delivered,
      [
        new OrderItem(5, 'USB-C Cable 3-Pack', $r('app.media.icon_product'), 2, 15.99)
      ],
      31.98,
      '2023-12-10',
      'Dec 15, 2023',
      [],
      '123 Main Street, City'
    )
  ];
}

export function getOrderById(orderId: string): Order | undefined {
  const allOrders = [...getActiveOrders(), ...getPastOrders()];
  return allOrders.find(o => o.id === orderId);
}
