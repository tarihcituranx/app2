export class Stop {
  id: number
  name: string
  lat: number
  lng: number
  distance?: number

  constructor(id: number, name: string, lat: number, lng: number, distance?: number) {
    this.id = id
    this.name = name
    this.lat = lat
    this.lng = lng
    this.distance = distance
  }
}
