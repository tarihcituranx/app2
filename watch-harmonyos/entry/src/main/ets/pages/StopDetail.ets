import { TransitApi } from '../api/TransitApi';
import { BusArrival } from '../model/BusArrival';
import { FavoritesManager } from '../data/FavoritesManager';

class StopDetailParams {
  stopId: number = 0
  stopName: string = ''
}

@Entry
@Component
struct StopDetail {
  @State stopId: number = 0
  @State stopName: string = ''
  @State arrivals: BusArrival[] = []
  @State isLoading: boolean = true
  @State isFavorite: boolean = false
  
  private api: TransitApi = new TransitApi()
  private favoritesManager: FavoritesManager | null = null

  aboutToAppear() {
    this.favoritesManager = new FavoritesManager(getContext(this))
    
    // Get params from router
    const params = getContext(this).getAbility().want.parameters as StopDetailParams
    if (params) {
      this.stopId = params.stopId
      this.stopName = params.stopName
    }
    
    this.isFavorite = this.favoritesManager?.isFavorite(this.stopId) ?? false
    this.loadArrivals()
    
    // Auto refresh every 30 seconds
    setInterval(() => {
      this.loadArrivals()
    }, 30000)
  }

  async loadArrivals() {
    this.isLoading = true
    this.arrivals = await this.api.getStopArrivals(this.stopId)
    this.isLoading = false
  }

  toggleFavorite() {
    if (this.favoritesManager) {
      this.isFavorite = this.favoritesManager.toggleFavorite(this.stopId)
    }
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
        
        Text(this.stopName || 'Durak Detayı')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        Button(this.isFavorite ? '★' : '☆')
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
          .fontSize(24)
          .fontColor(this.isFavorite ? '#FF9800' : '#888888')
          .onClick(() => {
            this.toggleFavorite()
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .backgroundColor('#1E88E5')

      // Subtitle
      Row() {
        Text('Gelecek Otobüsler')
          .fontSize(14)
          .fontColor('#888888')
        
        Text('• Canlı')
          .fontSize(12)
          .fontColor('#4CAF50')
          .margin({ left: 8 })
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#1E1E1E')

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
      } else if (this.arrivals.length === 0) {
        Column() {
          Text('🚌')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('Yaklaşan otobüs yok')
            .fontSize(16)
            .fontColor('#888888')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.arrivals, (arrival: BusArrival) => {
            ListItem() {
              this.ArrivalCard(arrival)
            }
          })
        }
        .layoutWeight(1)
        .backgroundColor('#121212')
        .divider({ strokeWidth: 1, color: '#333333' })
      }

      // Refresh button
      Button('Yenile')
        .width('90%')
        .height(44)
        .backgroundColor('#1E88E5')
        .fontColor('#FFFFFF')
        .margin(16)
        .onClick(() => {
          this.loadArrivals()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#121212')
  }

  @Builder
  ArrivalCard(arrival: BusArrival) {
    Row() {
      // Route badge
      Column() {
        Text(arrival.route)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(56)
      .height(56)
      .backgroundColor('#1E88E5')
      .borderRadius(28)
      .justifyContent(FlexAlign.Center)

      // Info
      Column() {
        Text(arrival.destination)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        Text(arrival.isRealtime ? 'Gerçek zamanlı' : 'Tahmini')
          .fontSize(12)
          .fontColor(arrival.isRealtime ? '#4CAF50' : '#FFC107')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      // Arrival time
      Column() {
        Text(arrival.arrivalText)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(arrival.arrivalMinutes <= 5 ? '#4CAF50' : '#FFFFFF')
      }
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height(80)
    .padding(12)
    .backgroundColor('#1E1E1E')
  }
}
