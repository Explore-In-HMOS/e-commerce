import {
  AppConstants, Cart, RawProduct, ProductDataService, VoiceCommandCallback, VoiceCommandManager,
  VoiceCommandResult, VoiceCommandType, mapRawProductToProduct, fullTextSearch, SearchMatchMode,
  FilterState, FilterDialog, applyFilters, extractUniqueCategories, SearchHistoryManager
} from 'commons_lib';
import { common } from '@kit.AbilityKit';
import { SearchProductListItem } from './SearchProductListItem';
import { VoiceSearchOverlay } from './VoiceSearchOverlay';
import { SearchHeader } from './SearchHeader';
import { RecentSearchesSection } from './RecentSearchesSection';
import { SearchEmptyState } from './SearchEmptyState';

@Component
export struct SearchScreen {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume cart: Cart;
  @Consume selectedProduct: RawProduct | null;
  @State searchQuery: string = '';
  @State searchResults: RawProduct[] = [];
  @State recentSearches: string[] = [];
  @State isSearching: boolean = false;
  @State popularProducts: RawProduct[] = [];
  @State isListening: boolean = false;
  @State voiceInput: string = '';
  @State filterState: FilterState = new FilterState();
  @State availableCategories: string[] = [];
  @State searchMatchMode: SearchMatchMode = SearchMatchMode.and;
  private voiceManager: VoiceCommandManager | null = null;
  private searchHistoryManager: SearchHistoryManager | null = null;
  private filterDialogController: CustomDialogController | null = null;

  async aboutToAppear(): Promise<void> {
    const dataService = ProductDataService.getInstance();
    this.popularProducts = dataService.getBestSellers(6);
    this.availableCategories = extractUniqueCategories(dataService.getProducts());
    this.initializeVoiceManager();
    await this.initSearchHistory();
  }

  async initSearchHistory(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.searchHistoryManager = SearchHistoryManager.getInstance(context);
      await this.searchHistoryManager.init();
      this.recentSearches = this.searchHistoryManager.getRecentSearches(5);
    } catch (error) {
      console.error('Init search history error:', error);
      this.recentSearches = ['Earbuds', 'Charger', 'Cable'];
    }
  }

  private showToast(message: string): void {
    try {
      this.getUIContext()?.getPromptAction()?.showToast({ message });
    } catch (error) {
      console.warn('Toast failed', error);
    }
  }

  async performSearch(): Promise<void> {
    if (this.searchQuery.trim().length === 0) {
      this.searchResults = [];
      return;
    }
    this.isSearching = true;
    const dataService = ProductDataService.getInstance();
    let results = fullTextSearch(dataService.getProducts(), this.searchQuery, this.searchMatchMode);
    if (this.filterState.hasActiveFilters()) {
      results = applyFilters(results, this.filterState);
    }
    this.searchResults = results;
    this.isSearching = false;
    if (this.searchHistoryManager && this.searchQuery.trim().length >= 2) {
      await this.searchHistoryManager.addSearch(this.searchQuery);
      this.recentSearches = this.searchHistoryManager.getRecentSearches(5);
    }
  }

  openFilterDialog(): void {
    this.filterDialogController = new CustomDialogController({
      builder: FilterDialog({
        filterState: this.filterState,
        availableCategories: this.availableCategories,
        onApply: () => { if (this.searchQuery.trim().length > 0) {this.performSearch();} }
      }),
      alignment: DialogAlignment.Bottom,
      customStyle: true,
      autoCancel: true
    });
    this.filterDialogController.open();
  }

  build() {
    Column() {
      SearchHeader({
        searchQuery: this.searchQuery,
        isListening: this.isListening,
        activeFilterCount: this.filterState.getActiveFilterCount(),
        onSearch: () => { this.performSearch(); },
        onClear: () => { this.searchQuery = ''; this.searchResults = []; },
        onFilter: () => { this.openFilterDialog(); },
        onVoiceSearch: () => { this.pageInfos.pushPathByName('VoiceSearch', null); }
      })

      Stack() {
        Scroll() {
          Column() {
            if (this.searchQuery.length === 0) {
              this.defaultContentBuilder();
            } else if (this.isSearching || this.searchResults.length === 0) {
              SearchEmptyState({ searchQuery: this.searchQuery, isLoading: this.isSearching })
            } else {
              this.searchResultsBuilder();
            }
          }.padding(12)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .width('100%')
        .height('100%')

        if (this.isListening) {
          VoiceSearchOverlay({
            voiceInput: this.voiceInput,
            onInputChange: (value: string) => { this.voiceInput = value; },
            onCancel: () => { this.stopVoiceSearch(); },
            onApply: () => { this.applyVoiceCommand(); }
          })
        }
      }.layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.BACKGROUND_COLOR)
  }

  @Builder
  defaultContentBuilder() {
    Column() {
      if (this.recentSearches.length > 0) {
        RecentSearchesSection({
          recentSearches: this.recentSearches,
          onSearchSelect: (search: string) => { this.searchQuery = search; this.performSearch(); },
          onClear: () => { this.recentSearches = []; }
        })
      }

      Text('Popular Products')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 12 })

      ForEach(this.popularProducts, (product: RawProduct) => {
        SearchProductListItem({
          product: product,
          stockLabel: this.getStockLabel(product),
          onAddToCart: () => {
            this.cart.addItem(mapRawProductToProduct(product));
            this.showToast('Added to cart');
          },
          onSelectProduct: () => {
            this.selectedProduct = product;
            this.pageInfos.pushPathByName('ProductDetail', null);
          }
        })
      }, (item: string) => item)
    }
  }

  @Builder
  searchResultsBuilder() {
    Column() {
      Text(`${this.searchResults.length} results for ` + this.searchQuery)
        .fontSize(12)
        .fontColor(AppConstants.TEXT_SECONDARY)
        .width('100%')
        .margin({ bottom: 12 })

      ForEach(this.searchResults, (product: RawProduct) => {
        SearchProductListItem({
          product: product,
          stockLabel: this.getStockLabel(product),
          onAddToCart: () => {
            this.cart.addItem(mapRawProductToProduct(product));
            this.showToast('Added to cart');
          },
          onSelectProduct: () => {
            this.selectedProduct = product;
            this.pageInfos.pushPathByName('ProductDetail', null);
          }
        })
      }, (item: string) => item)
    }
  }

  private initializeVoiceManager(): void {
    if (this.voiceManager) {return;}
    const callbacks: VoiceCommandCallback = {
      onSearchCommand: (query: string) => { this.searchQuery = query; this.performSearch(); },
      onAddToCartCommand: (productName: string) => {
        const match = ProductDataService.getInstance().searchProducts(productName)[0];
        if (match) {
          this.cart.addItem(mapRawProductToProduct(match));
          this.showToast(`Added ${match.title} to cart`);
        } else {
          this.showToast('No matching product found');
        }
      },
      onCheckOrderCommand: () => { this.showToast('Order status: In Transit'); },
      onReorderCommand: (productName: string) => { this.showToast(`Reorder requested for ${productName}`); },
      onNavigateCommand: (target: string) => { this.showToast(`Navigate to ${target}`); }
    };
    this.voiceManager = new VoiceCommandManager(callbacks);
  }

  private stopVoiceSearch(): void {
    this.isListening = false;
    this.voiceInput = '';
    this.voiceManager?.stopListening();
  }

  private applyVoiceCommand(): void {
    const spokenText = this.voiceInput.trim();
    if (spokenText.length === 0) {
      this.showToast('Please enter a command');
      return;
    }
    const result: VoiceCommandResult = this.voiceManager?.parseCommand(spokenText) ??
      { type: VoiceCommandType.search, query: spokenText, confidence: 0.5 };
    this.voiceManager?.executeCommand(result);
    let feedback = VoiceCommandManager.getVoiceFeedback(result);
    if (result.type === VoiceCommandType.checkOrder) {
      feedback = 'Your order is in transit and arrives in 2 days';
    }
    this.voiceManager?.speakFeedback(feedback);
    this.stopVoiceSearch();
  }

  private getStockLabel(product: RawProduct): string {
    if (product.isAlmostSoldOut) {return 'Almost Sold Out';}
    if (product.isAboutToBeExhausted) {return 'Low Stock';}
    return '';
  }
}
