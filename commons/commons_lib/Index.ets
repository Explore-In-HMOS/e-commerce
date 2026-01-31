// Commons Library Index - Export all modules
// Models
export { Product } from './src/main/ets/models/ProductModel';
export { Order, OrderStatus, OrderItem, TrackingStep, OrderManager } from './src/main/ets/models/OrderModel';
export { Cart, CartItem } from './src/main/ets/models/CartModel';
export { Category } from './src/main/ets/models/CategoryModel';
export { Address, AddressManager } from './src/main/ets/models/AddressModel';
export { WishlistManager, WishlistItem, createRawProductFromWishlistItem } from './src/main/ets/models/WishlistModel';
export { ReviewManager, Review, ProductRating } from './src/main/ets/models/ReviewModel';
export { RecentlyViewedManager, RecentlyViewedItem } from './src/main/ets/models/RecentlyViewedModel';
export { SearchFilters, FilterChip, getSortLabel } from './src/main/ets/models/SearchFilterModel';
export { FilterState, SortOption, PriceRange } from './src/main/ets/models/FilterState';

// ViewModels
export { getRecommendedProducts, getFlashSaleProducts, searchProducts, getProductById } from './src/main/ets/viewmodels/ProductViewModel';
export { getActiveOrders, getPastOrders, getOrderById } from './src/main/ets/viewmodels/OrderViewModel';

// Services
export { ProductDataService, RawProduct, RawCategory, RawSubcategory } from './src/main/ets/services/ProductDataService';
export { MobileConnectionService, ConnectionStatus, ConnectionInfo, SyncCallback } from './src/main/ets/services/MobileConnectionService';

// Constants
export { AppConstants } from './src/main/ets/constants/AppConstants';

// Utils
export { VoiceCommandManager, VoiceCommandType, VoiceCommandResult, VoiceCommandCallback } from './src/main/ets/utils/VoiceCommandManager';
export { getRawProductImage, mapRawProductToProduct } from './src/main/ets/utils/ProductMapper';
export { AnimationConstants, createBounceAnimation, createShakeAnimation } from './src/main/ets/utils/AnimationConstants';
export { fullTextSearch, SearchMatchMode } from './src/main/ets/utils/SearchUtils';
export { applyFilters, sortProducts, extractUniqueCategories, getCategoryDisplayName } from './src/main/ets/utils/FilterUtils';

// Managers
export { SearchHistoryManager, SearchHistoryItem } from './src/main/ets/manager/SearchHistoryManager';

// Dialogs
export { SpinWheelDialog } from './src/main/ets/dialogs/SpinWheelDialog';
export { FilterDialog } from './src/main/ets/dialogs/FilterDialog';
