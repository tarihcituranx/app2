package com.samsuntransit.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.samsuntransit.app.data.model.Stop
import com.samsuntransit.app.data.model.StopWithDistance
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

class NearbyViewModel : ViewModel() {
    private val _nearbyStops = MutableStateFlow<List<StopWithDistance>>(emptyList())
    val nearbyStops: StateFlow<List<StopWithDistance>> = _nearbyStops.asStateFlow()

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()

    private val _hasLocationPermission = MutableStateFlow(false)
    val hasLocationPermission: StateFlow<Boolean> = _hasLocationPermission.asStateFlow()

    private var currentLatitude: Double = 41.2867
    private var currentLongitude: Double = 36.33

    init {
        loadNearbyStops()
    }

    fun refreshLocation() {
        loadNearbyStops()
    }

    fun requestLocationPermission() {
        _hasLocationPermission.value = true
        loadNearbyStops()
    }

    private fun loadNearbyStops() {
        viewModelScope.launch {
            _isLoading.value = true
            _errorMessage.value = null

            try {
                val allStops = listOf(
                    Stop("1", "Atakum Belediyesi", "101", 41.2867, 36.3300),
                    Stop("2", "Meydan", "102", 41.2900, 36.3350),
                    Stop("3", "Samsun Otogar", "103", 41.2800, 36.3200),
                    Stop("4", "Cumhuriyet Meydanı", "104", 41.2920, 36.3380),
                    Stop("5", "Kızılırmak", "105", 41.2850, 36.3250)
                )

                _nearbyStops.value = allStops.map { stop ->
                    val distance = calculateDistance(
                        currentLatitude, currentLongitude,
                        stop.latitude, stop.longitude
                    )
                    StopWithDistance(stop, distance)
                }.sortedBy { it.distance }

            } catch (e: Exception) {
                _errorMessage.value = "Konum alınırken hata oluştu: ${e.message}"
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun onStopSelected(stop: Stop) {}
    fun toggleFavorite(stop: Stop) {}

    private fun calculateDistance(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Float {
        val R = 6371f
        val latDistance = Math.toRadians(lat2 - lat1)
        val lonDistance = Math.toRadians(lon2 - lon1)
        val a = sin(latDistance / 2) * sin(latDistance / 2) +
                cos(Math.toRadians(lat1)) * cos(Math.toRadians(lat2)) *
                sin(lonDistance / 2) * sin(lonDistance / 2)
        val c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return (R * c * 1000).toFloat()
    }
}