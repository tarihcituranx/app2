package com.samsuntransit.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class SettingsViewModel : ViewModel() {
    private val _notificationsEnabled = MutableStateFlow(true)
    val notificationsEnabled: StateFlow<Boolean> = _notificationsEnabled.asStateFlow()

    private val _nearbyRadius = MutableStateFlow(500f)
    val nearbyRadius: StateFlow<Float> = _nearbyRadius.asStateFlow()

    private val _darkMode = MutableStateFlow(false)
    val darkMode: StateFlow<Boolean> = _darkMode.asStateFlow()

    fun setNotificationsEnabled(enabled: Boolean) {
        viewModelScope.launch { _notificationsEnabled.value = enabled }
    }

    fun setNearbyRadius(radius: Float) {
        viewModelScope.launch { _nearbyRadius.value = radius }
    }

    fun setDarkMode(enabled: Boolean) {
        viewModelScope.launch { _darkMode.value = enabled }
    }

    fun onAboutClicked() {}
    fun onPrivacyClicked() {}
}