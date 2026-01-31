// Voice Command Manager for wearable e-commerce app
// Uses Speech Kit for voice recognition and synthesis

export enum VoiceCommandType {
  search = 'search',
  addToCart = 'add_to_cart',
  checkOrder = 'check_order',
  reorder = 'reorder',
  navigate = 'navigate',
  unknown = 'unknown'
}

export interface VoiceCommandResult {
  type: VoiceCommandType;
  query: string;
  productName?: string;
  navigationTarget?: string;
  confidence: number;
}

export interface VoiceCommandCallback {
  onSearchCommand: (query: string) => void;
  onAddToCartCommand: (productName: string) => void;
  onCheckOrderCommand: () => void;
  onReorderCommand: (productName: string) => void;
  onNavigateCommand: (target: string) => void;
}

export class VoiceCommandManager {
  private isListening: boolean = false;
  private callback: VoiceCommandCallback | null = null;

  // Command patterns for recognition
  private static readonly SEARCH_PATTERNS: string[] = [
    'search for', 'find', 'look for', 'show me'
  ];

  private static readonly ADD_CART_PATTERNS: string[] = [
    'add to cart', 'add', 'buy', 'purchase'
  ];

  private static readonly ORDER_PATTERNS: string[] = [
    'where is my order', 'track order', 'check order', 'order status'
  ];

  private static readonly REORDER_PATTERNS: string[] = [
    'reorder', 'order again', 'buy again'
  ];

  private static readonly NAVIGATE_PATTERNS: string[] = [
    'go to', 'open', 'show'
  ];

  constructor(callback: VoiceCommandCallback) {
    this.callback = callback;
  }

  // Start voice recognition
  startListening(): void {
    this.isListening = true;
    // In a real implementation, this would initialize Speech Kit

  }

  // Stop voice recognition
  stopListening(): void {
    this.isListening = false;

  }

  // Check if currently listening
  getIsListening(): boolean {
    return this.isListening;
  }

  // Parse voice command from text
  parseCommand(text: string): VoiceCommandResult {
    const lowerText = text.toLowerCase().trim();

    // Check for search commands
    for (const pattern of VoiceCommandManager.SEARCH_PATTERNS) {
      if (lowerText.startsWith(pattern)) {
        const query = lowerText.replace(pattern, '').trim();
        return {
          type: VoiceCommandType.search,
          query: query,
          confidence: 0.9
        };
      }
    }

    // Check for add to cart commands
    for (const pattern of VoiceCommandManager.ADD_CART_PATTERNS) {
      if (lowerText.includes(pattern)) {
        const productName = lowerText.replace(pattern, '').trim();
        return {
          type: VoiceCommandType.addToCart,
          query: text,
          productName: productName,
          confidence: 0.85
        };
      }
    }

    // Check for order status commands
    for (const pattern of VoiceCommandManager.ORDER_PATTERNS) {
      if (lowerText.includes(pattern)) {
        return {
          type: VoiceCommandType.checkOrder,
          query: text,
          confidence: 0.95
        };
      }
    }

    // Check for reorder commands
    for (const pattern of VoiceCommandManager.REORDER_PATTERNS) {
      if (lowerText.includes(pattern)) {
        const productName = lowerText.replace(pattern, '').trim();
        return {
          type: VoiceCommandType.reorder,
          query: text,
          productName: productName,
          confidence: 0.85
        };
      }
    }

    // Check for navigation commands
    for (const pattern of VoiceCommandManager.NAVIGATE_PATTERNS) {
      if (lowerText.startsWith(pattern)) {
        const target = lowerText.replace(pattern, '').trim();
        return {
          type: VoiceCommandType.navigate,
          query: text,
          navigationTarget: this.normalizeNavigationTarget(target),
          confidence: 0.8
        };
      }
    }

    // Unknown command - treat as search
    return {
      type: VoiceCommandType.search,
      query: text,
      confidence: 0.5
    };
  }

  // Execute the parsed command
  executeCommand(result: VoiceCommandResult): void {
    if (!this.callback) {return;}

    switch (result.type) {
      case VoiceCommandType.search:
        this.callback.onSearchCommand(result.query);
        break;
      case VoiceCommandType.addToCart:
        if (result.productName) {
          this.callback.onAddToCartCommand(result.productName);
        }
        break;
      case VoiceCommandType.checkOrder:
        this.callback.onCheckOrderCommand();
        break;
      case VoiceCommandType.reorder:
        if (result.productName) {
          this.callback.onReorderCommand(result.productName);
        }
        break;
      case VoiceCommandType.navigate:
        if (result.navigationTarget) {
          this.callback.onNavigateCommand(result.navigationTarget);
        }
        break;
    }
  }

  // Normalize navigation targets
  private normalizeNavigationTarget(target: string): string {
    const targetMap = new Map<string, string>([
      ['home', 'home'],
      ['search', 'search'],
      ['categories', 'categories'],
      ['category', 'categories'],
      ['cart', 'cart'],
      ['shopping cart', 'cart'],
      ['account', 'account'],
      ['profile', 'account'],
      ['orders', 'orders'],
      ['my orders', 'orders'],
      ['settings', 'settings']
    ]);

    return targetMap.get(target) ?? 'home';
  }

  // Generate voice feedback text
  static getVoiceFeedback(result: VoiceCommandResult): string {
    switch (result.type) {
      case VoiceCommandType.search:
        return `Searching for ${result.query}`;
      case VoiceCommandType.addToCart:
        return `Adding ${result.productName} to cart`;
      case VoiceCommandType.checkOrder:
        return `Checking your order status`;
      case VoiceCommandType.reorder:
        return `Reordering ${result.productName}`;
      case VoiceCommandType.navigate:
        return `Opening ${result.navigationTarget}`;
      default:
        return `I didn't understand that command`;
    }
  }

  // Speak feedback using text-to-speech
  speakFeedback(text: string): void {
    // In a real implementation, this would use Speech Kit TTS

    console.info(`[VoiceCommand] Speaking: ` + text);
  }

  // Available voice commands help text
  static getHelpText(): string[] {
    return [
      '"Search for [product]" - Search products',
      '"Add [product] to cart" - Add item to cart',
      '"Where is my order" - Check order status',
      '"Reorder [product]" - Reorder past items',
      '"Go to [page]" - Navigate to a page'
    ];
  }
}
