import { TransitApi } from '../api/TransitApi';
import { Stop } from '../model/Stop';
import { FavoritesManager } from '../data/FavoritesManager';

@Entry
@Component
struct Index {
  @State searchQuery: string = ''
  @State stops: Stop[] = []
  @State isLoading: boolean = false
  @State selectedTab: number = 0
  
  private api: TransitApi = new TransitApi()
  private favoritesManager: FavoritesManager | null = null

  aboutToAppear() {
    this.favoritesManager = new FavoritesManager(getContext(this))
    this.loadNearbyStops()
  }

  async loadNearbyStops() {
    this.isLoading = true
    // Mock location - Atakum
    this.stops = await this.api.getNearbyStops(41.2867, 36.3314)
    this.isLoading = false
  }

  async searchStops() {
    if (this.searchQuery.length < 2) {
      return
    }
    this.isLoading = true
    this.stops = await this.api.searchStops(this.searchQuery)
    this.isLoading = false
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('🚌 Samsun Transit')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width('100%')
      .height(48)
      .backgroundColor('#1E88E5')
      .justifyContent(FlexAlign.Center)

      // Search Bar (only for search tab)
      if (this.selectedTab === 1) {
        Row() {
          TextInput({ placeholder: 'Durak ara...', text: $$searchQuery })
            .width('75%')
            .height(36)
            .backgroundColor('#333333')
            .fontColor('#FFFFFF')
            .placeholderColor('#888888')
            .borderRadius(8)
            .onChange((value: string) => {
              this.searchQuery = value
            })
          
          Button('Ara')
            .width('20%')
            .height(36)
            .backgroundColor('#FF9800')
            .fontColor('#FFFFFF')
            .fontSize(14)
            .onClick(() => {
              this.searchStops()
            })
        }
        .width('100%')
        .padding(8)
        .backgroundColor('#1E1E1E')
      }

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
      } else if (this.stops.length === 0) {
        Column() {
          Text('🚏')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('Durak bulunamadı')
            .fontSize(16)
            .fontColor('#888888')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.stops, (stop: Stop) => {
            ListItem() {
              this.StopCard(stop)
            }
          })
        }
        .layoutWeight(1)
        .backgroundColor('#121212')
        .divider({ strokeWidth: 1, color: '#333333' })
      }

      // Bottom Navigation
      this.BottomNav()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#121212')
  }

  @Builder
  StopCard(stop: Stop) {
    Row() {
      Column() {
        Text(stop.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        if (stop.distance !== undefined) {
          Text(`${stop.distance}m uzaklıkta`)
            .fontSize(12)
            .fontColor('#888888')
            .margin({ top: 4 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // Favorite button
      Button(this.favoritesManager?.isFavorite(stop.id) ? '★' : '☆')
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .fontSize(20)
        .fontColor(this.favoritesManager?.isFavorite(stop.id) ? '#FF9800' : '#888888')
        .onClick(() => {
          this.favoritesManager?.toggleFavorite(stop.id)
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

  @Builder
  BottomNav() {
    Row() {
      this.NavButton('Yakınımda', 0, '📍')
      this.NavButton('Ara', 1, '🔍')
      this.NavButton('Favoriler', 2, '⭐')
    }
    .width('100%')
    .height(56)
    .backgroundColor('#1E1E1E')
    .border({ width: { top: 1 }, color: '#333333' })
  }

  @Builder
  NavButton(label: string, index: number, icon: string) {
    Column() {
      Text(icon)
        .fontSize(20)
      Text(label)
        .fontSize(10)
        .margin({ top: 2 })
    }
    .width('33%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.selectedTab === index ? '#1E88E515' : Color.Transparent)
    .onClick(() => {
      this.selectedTab = index
      if (index === 0) {
        this.loadNearbyStops()
      } else if (index === 2) {
        // Navigate to favorites
      }
    })
  }
}
