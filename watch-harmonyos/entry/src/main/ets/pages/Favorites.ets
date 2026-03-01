import { TransitApi } from '../api/TransitApi';
import { Stop } from '../model/Stop';
import { FavoritesManager } from '../data/FavoritesManager';

@Entry
@Component
struct Favorites {
  @State favoriteStops: Stop[] = []
  @State isLoading: boolean = true
  
  private api: TransitApi = new TransitApi()
  private favoritesManager: FavoritesManager | null = null

  aboutToAppear() {
    this.favoritesManager = new FavoritesManager(getContext(this))
    this.loadFavorites()
  }

  async loadFavorites() {
    this.isLoading = true
    
    if (!this.favoritesManager) {
      this.isLoading = false
      return
    }
    
    const favoriteIds = this.favoritesManager.getFavorites()
    
    if (favoriteIds.length === 0) {
      this.favoriteStops = []
      this.isLoading = false
      return
    }
    
    // Search for all favorite stops
    const allStops: Stop[] = []
    for (const id of favoriteIds) {
      const stops = await this.api.searchStops(id.toString())
      const stop = stops.find(s => s.id === id)
      if (stop) {
        allStops.push(stop)
      }
    }
    
    this.favoriteStops = allStops
    this.isLoading = false
  }

  removeFavorite(stopId: number) {
    this.favoritesManager?.removeFavorite(stopId)
    this.favoriteStops = this.favoriteStops.filter(s => s.id !== stopId)
  }

  build() {
    Column() {
      // Header
      Row() {
        Button('←')
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
          .fontSize(24)
          .fontColor('#FFFFFF')
          .onClick(() => {
            // Navigate back
          })
        
        Text('Favori Duraklar')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Blank().width(40)
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .backgroundColor('#1E88E5')

      // Content
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#1E88E5')
          Text('Yükleniyor...')
            .fontSize(14)
            .fontColor('#888888')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.favoriteStops.length === 0) {
        Column() {
          Text('⭐')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('Favori durak yok')
            .fontSize(16)
            .fontColor('#888888')
            .margin({ bottom: 8 })
          Text('Durakları favorilere eklemek için yıldız ikonuna tıklayın')
            .fontSize(12)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .padding({ left: 32, right: 32 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.favoriteStops, (stop: Stop) => {
            ListItem() {
              this.FavoriteCard(stop)
            }
          })
        }
        .layoutWeight(1)
        .backgroundColor('#121212')
        .divider({ strokeWidth: 1, color: '#333333' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#121212')
  }

  @Builder
  FavoriteCard(stop: Stop) {
    Row() {
      Column() {
        Text(stop.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        Text(`#${stop.id}`)
          .fontSize(12)
          .fontColor('#888888')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // Remove button
      Button('🗑️')
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .fontSize(18)
        .onClick(() => {
          this.removeFavorite(stop.id)
        })
    }
    .width('100%')
    .height(64)
    .padding(12)
    .backgroundColor('#1E1E1E')
    .onClick(() => {
      // Navigate to stop detail
    })
  }
}
