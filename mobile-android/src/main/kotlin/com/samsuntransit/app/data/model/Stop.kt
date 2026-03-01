package com.samsuntransit.app.data.model

data class Stop(
    val id: String,
    val name: String,
    val code: String,
    val latitude: Double,
    val longitude: Double,
    val isFavorite: Boolean = false
)

data class StopWithDistance(
    val stop: Stop,
    val distance: Float // in meters
)

data class Route(
    val id: String,
    val shortName: String,
    val longName: String,
    val color: String? = null
)

data class BusArrival(
    val routeId: String,
    val routeName: String,
    val destination: String,
    val arrivalTime: String, // formatted time (e.g., "5 dk")
    val isRealtime: Boolean = true
)