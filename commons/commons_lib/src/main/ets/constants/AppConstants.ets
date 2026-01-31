// App constants for wearable e-commerce app
export class AppConstants {
  // Colors
  static readonly PRIMARY_COLOR: string = '#FF6B00';
  static readonly SECONDARY_COLOR: string = '#1A1A1A';
  static readonly SUCCESS_COLOR: string = '#4CAF50';
  static readonly WARNING_COLOR: string = '#FF9800';
  static readonly ERROR_COLOR: string = '#F44336';
  static readonly BACKGROUND_COLOR: string = '#000000';
  static readonly SURFACE_COLOR: string = '#1E1E1E';
  static readonly TEXT_PRIMARY: string = '#FFFFFF';
  static readonly TEXT_SECONDARY: string = '#B0B0B0';
  static readonly DETAIL_BACKGROUND: string = '#0f1012';
  static readonly DETAIL_CARD: string = '#1b1e23';
  static readonly DETAIL_CARD_BORDER: string = '#2c3037';
  static readonly DETAIL_TEXT_PRIMARY: string = '#ffffff';
  static readonly DETAIL_TEXT_SECONDARY: string = '#8d929a';
  static readonly DETAIL_TEXT_MUTED: string = '#c8ccd2';
  static readonly DETAIL_SUCCESS: string = '#35d07f';
  static readonly DETAIL_ACCENT_ORANGE: string = '#ff8a2a';
  static readonly DETAIL_ACCENT_RED: string = '#e5484d';
  static readonly DETAIL_ACCENT_BLUE: string = '#2f80ed';
  static readonly DETAIL_DISCOUNT_TEXT: string = '#1a140c';
  static readonly DETAIL_STAR_ACTIVE: string = '#f2c94c';
  static readonly DETAIL_STAR_INACTIVE: string = '#3a3e45';
  static readonly DETAIL_WISHLIST_SELECTED_BG: string = '#2f1d1e';
  static readonly DETAIL_WISHLIST_SELECTED_TEXT: string = '#f26a6f';

  // Dimensions for wearable
  static readonly WATCH_SCREEN_SIZE: number = 466;
  static readonly CARD_BORDER_RADIUS: number = 16;
  static readonly BUTTON_BORDER_RADIUS: number = 20;
  static readonly ICON_SIZE_SMALL: number = 16;
  static readonly ICON_SIZE_MEDIUM: number = 24;
  static readonly ICON_SIZE_LARGE: number = 32;

  // Font sizes for wearable
  static readonly FONT_SIZE_SMALL: number = 12;
  static readonly FONT_SIZE_MEDIUM: number = 14;
  static readonly FONT_SIZE_LARGE: number = 16;
  static readonly FONT_SIZE_TITLE: number = 18;
  static readonly FONT_SIZE_HEADER: number = 20;

  // Spacing
  static readonly SPACING_XS: number = 4;
  static readonly SPACING_SM: number = 8;
  static readonly SPACING_MD: number = 12;
  static readonly SPACING_LG: number = 16;
  static readonly SPACING_XL: number = 24;

  // Tab indices
  static readonly TAB_HOME: number = 0;
  static readonly TAB_SEARCH: number = 1;
  static readonly TAB_CATEGORIES: number = 2;
  static readonly TAB_CART: number = 3;
  static readonly TAB_ACCOUNT: number = 4;

  // Storage keys
  static readonly KEY_CART: string = 'cart_data';
  static readonly KEY_RECENT_SEARCHES: string = 'recent_searches';
  static readonly KEY_USER_TOKEN: string = 'user_token';
}
