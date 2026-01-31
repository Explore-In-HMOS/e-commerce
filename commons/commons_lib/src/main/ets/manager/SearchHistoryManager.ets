import { preferences } from '@kit.ArkData';

const PREFERENCES_NAME: string = 'SearchHistoryStore';
const HISTORY_KEY: string = 'search_history';
const MAX_HISTORY_ITEMS: number = 20;

export interface SearchHistoryItem {
  query: string;
  timestamp: number;
}

export class SearchHistoryManager {
  private preferences?: preferences.Preferences;
  private context: Context;
  private static instance: SearchHistoryManager;
  private historyCache: SearchHistoryItem[] = [];

  private constructor(context: Context) {
    this.context = context;
  }

  public static getInstance(context: Context): SearchHistoryManager {
    if (!SearchHistoryManager.instance) {
      SearchHistoryManager.instance = new SearchHistoryManager(context);
    }
    return SearchHistoryManager.instance;
  }

  async init(): Promise<void> {
    try {
      this.preferences = await preferences.getPreferences(this.context, PREFERENCES_NAME);
      await this.loadHistory();
    } catch (error) {
      console.error('SearchHistoryManager init error:', error);
    }
  }

  private async loadHistory(): Promise<void> {
    if (!this.preferences) {return;}

    try {
      const hasKey = await this.preferences.has(HISTORY_KEY);
      if (hasKey) {
        const data = await this.preferences.get(HISTORY_KEY, '[]');
        this.historyCache = JSON.parse(data as string) as SearchHistoryItem[];
      }
    } catch (error) {
      console.error('Load history error:', error);
      this.historyCache = [];
    }
  }

  private async saveHistory(): Promise<void> {
    if (!this.preferences) {return;}

    try {
      await this.preferences.put(HISTORY_KEY, JSON.stringify(this.historyCache));
      await this.preferences.flush();
    } catch (error) {
      console.error('Save history error:', error);
    }
  }

  async addSearch(query: string): Promise<void> {
    if (!query || query.trim().length === 0) {return;}

    const trimmedQuery = query.trim();

    this.historyCache = this.historyCache.filter(item =>
      item.query.toLowerCase() !== trimmedQuery.toLowerCase()
    );

    const newItem: SearchHistoryItem = {
      query: trimmedQuery,
      timestamp: Date.now()
    };
    this.historyCache.unshift(newItem);

    if (this.historyCache.length > MAX_HISTORY_ITEMS) {
      this.historyCache = this.historyCache.slice(0, MAX_HISTORY_ITEMS);
    }

    await this.saveHistory();
  }

  async removeSearch(query: string): Promise<void> {
    this.historyCache = this.historyCache.filter(item =>
      item.query.toLowerCase() !== query.toLowerCase()
    );
    await this.saveHistory();
  }

  async clearAllHistory(): Promise<void> {
    this.historyCache = [];
    await this.saveHistory();
  }

  getHistory(): SearchHistoryItem[] {
    return this.historyCache.slice();
  }

  getRecentSearches(limit: number = 10): string[] {
    return this.historyCache.slice(0, limit).map(item => item.query);
  }

  searchInHistory(query: string, limit: number = 10): string[] {
    if (!query || query.trim().length === 0) {
      return this.getRecentSearches(limit);
    }

    const lowerQuery = query.toLowerCase();
    return this.historyCache
      .filter(item => item.query.toLowerCase().includes(lowerQuery))
      .slice(0, limit)
      .map(item => item.query);
  }
}
