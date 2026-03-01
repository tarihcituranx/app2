import { http } from '@kit.NetworkKit';
import { Stop } from '../model/Stop';
import { BusArrival } from '../model/BusArrival';

export class TransitApi {
  private static readonly BASE_URL = 'https://samsuntransit.example.com/api';
  private http: http.HttpRequest;

  constructor() {
    this.http = http.createHttp();
  }

  async searchStops(query: string): Promise<Stop[]> {
    try {
      const response = await this.http.request(
        `${TransitApi.BASE_URL}/stops/search?q=${encodeURIComponent(query)}`,
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json'
          }
        }
      );

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString());
        return data.map((item: any) => new Stop(
          item.id,
          item.name,
          item.lat,
          item.lng
        ));
      }
      return [];
    } catch (error) {
      console.error('Search stops error:', error);
      return this.getMockStops();
    }
  }

  async getNearbyStops(lat: number, lng: number, radius: number = 1000): Promise<Stop[]> {
    try {
      const response = await this.http.request(
        `${TransitApi.BASE_URL}/stops/nearby?lat=${lat}&lng=${lng}&radius=${radius}`,
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json'
          }
        }
      );

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString());
        return data.map((item: any) => new Stop(
          item.id,
          item.name,
          item.lat,
          item.lng,
          item.distance
        ));
      }
      return [];
    } catch (error) {
      console.error('Nearby stops error:', error);
      return this.getMockNearbyStops();
    }
  }

  async getStopArrivals(stopId: number): Promise<BusArrival[]> {
    try {
      const response = await this.http.request(
        `${TransitApi.BASE_URL}/stops/${stopId}/arrivals`,
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json'
          }
        }
      );

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString());
        return data.map((item: any) => new BusArrival(
          item.route,
          item.destination,
          item.arrivalMinutes,
          item.isRealtime
        ));
      }
      return [];
    } catch (error) {
      console.error('Stop arrivals error:', error);
      return this.getMockArrivals();
    }
  }

  private getMockStops(): Stop[] {
    return [
      new Stop(1001, 'Atakum - Deniz', 41.2867, 36.3314),
      new Stop(1002, 'Atakum - İnönü Blv.', 41.2855, 36.3299),
      new Stop(1003, 'İlkadım - Çiftlik', 41.2923, 36.3367),
      new Stop(1004, 'Canik - Gençlik', 41.3012, 36.3421),
      new Stop(1005, 'Tekkeköy - Terminal', 41.3123, 36.3589)
    ];
  }

  private getMockNearbyStops(): Stop[] {
    return [
      new Stop(1001, 'Atakum - Deniz', 41.2867, 36.3314, 120),
      new Stop(1002, 'Atakum - İnönü Blv.', 41.2855, 36.3299, 250),
      new Stop(1003, 'İlkadım - Çiftlik', 41.2923, 36.3367, 380)
    ];
  }

  private getMockArrivals(): BusArrival[] {
    return [
      new BusArrival('5A', 'Atakum', 3, true),
      new BusArrival('12B', 'İlkadım', 8, true),
      new BusArrival('3C', 'Canik', 15, false),
      new BusArrival('7D', 'Tekkeköy', 22, true)
    ];
  }
}
