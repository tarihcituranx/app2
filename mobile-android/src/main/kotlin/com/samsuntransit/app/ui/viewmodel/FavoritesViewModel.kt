package com.samsuntransit.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.samsuntransit.app.data.model.Stop
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class FavoritesViewModel : ViewModel() {
    private val _favoriteStops = MutableStateFlow<List<Stop>>(emptyList())
    val favoriteStops: StateFlow<List<Stop>> = _favoriteStops.asStateFlow()

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading.asStateFlow()

    init {
        loadFavorites()
    }

    private fun loadFavorites() {
        viewModelScope.launch {
            _isLoading.value = true
            try {
                _favoriteStops.value = emptyList()
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun onStopSelected(stop: Stop) {}

    fun removeFromFavorites(stop: Stop) {
        viewModelScope.launch {
            _favoriteStops.value = _favoriteStops.value.filter { it.id != stop.id }
        }
    }

    fun refresh() {
        loadFavorites()
    }
}