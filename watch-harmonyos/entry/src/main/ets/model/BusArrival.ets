export class BusArrival {
  route: string
  destination: string
  arrivalMinutes: number
  isRealtime: boolean

  constructor(route: string, destination: string, arrivalMinutes: number, isRealtime: boolean) {
    this.route = route
    this.destination = destination
    this.arrivalMinutes = arrivalMinutes
    this.isRealtime = isRealtime
  }

  get arrivalText(): string {
    if (this.arrivalMinutes <= 0) {
      return 'Şimdi'
    } else if (this.arrivalMinutes < 60) {
      return `${this.arrivalMinutes} dk`
    } else {
      const hours = Math.floor(this.arrivalMinutes / 60)
      const mins = this.arrivalMinutes % 60
      return `${hours}s ${mins}dk`
    }
  }
}
