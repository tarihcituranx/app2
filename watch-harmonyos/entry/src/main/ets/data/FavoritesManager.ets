import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';

export class FavoritesManager {
  private static readonly KEY_FAVORITES = 'favorite_stops';
  private dataPreferences: preferences.Preferences | null = null;

  constructor(context: Context) {
    try {
      this.dataPreferences = preferences.getPreferencesSync(context, {
        name: 'transit_prefs'
      });
    } catch (err) {
      console.error('FavoritesManager init error:', err);
    }
  }

  getFavorites(): number[] {
    if (!this.dataPreferences) {
      return [];
    }
    try {
      const value = this.dataPreferences.getSync(FavoritesManager.KEY_FAVORITES, '[]') as string;
      return JSON.parse(value);
    } catch (err) {
      console.error('Get favorites error:', err);
      return [];
    }
  }

  addFavorite(stopId: number): void {
    if (!this.dataPreferences) {
      return;
    }
    try {
      const favorites = this.getFavorites();
      if (!favorites.includes(stopId)) {
        favorites.push(stopId);
        this.dataPreferences.putSync(FavoritesManager.KEY_FAVORITES, JSON.stringify(favorites));
        this.dataPreferences.flush();
      }
    } catch (err) {
      console.error('Add favorite error:', err);
    }
  }

  removeFavorite(stopId: number): void {
    if (!this.dataPreferences) {
      return;
    }
    try {
      const favorites = this.getFavorites();
      const index = favorites.indexOf(stopId);
      if (index > -1) {
        favorites.splice(index, 1);
        this.dataPreferences.putSync(FavoritesManager.KEY_FAVORITES, JSON.stringify(favorites));
        this.dataPreferences.flush();
      }
    } catch (err) {
      console.error('Remove favorite error:', err);
    }
  }

  isFavorite(stopId: number): boolean {
    return this.getFavorites().includes(stopId);
  }

  toggleFavorite(stopId: number): boolean {
    if (this.isFavorite(stopId)) {
      this.removeFavorite(stopId);
      return false;
    } else {
      this.addFavorite(stopId);
      return true;
    }
  }
}
