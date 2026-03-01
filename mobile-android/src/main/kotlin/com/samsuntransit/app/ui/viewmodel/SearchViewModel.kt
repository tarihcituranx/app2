package com.samsuntransit.app.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.samsuntransit.app.data.model.Stop
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class SearchViewModel : ViewModel() {
    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery.asStateFlow()

    private val _searchResults = MutableStateFlow<List<Stop>>(emptyList())
    val searchResults: StateFlow<List<Stop>> = _searchResults.asStateFlow()

    private val _recentSearches = MutableStateFlow<List<Stop>>(emptyList())
    val recentSearches: StateFlow<List<Stop>> = _recentSearches.asStateFlow()

    fun onSearchQueryChanged(query: String) {
        _searchQuery.value = query
        if (query.isEmpty()) {
            _searchResults.value = emptyList()
        } else {
            performSearch(query)
        }
    }

    fun search(query: String) {
        performSearch(query)
    }

    private fun performSearch(query: String) {
        viewModelScope.launch {
            // TODO: Implement actual search from database
            // For now, return dummy data for demonstration
            _searchResults.value = listOf(
                Stop("1", "Atakum Belediyesi", "101", 41.0, 36.0),
                Stop("2", "Meydan", "102", 41.1, 36.1),
                Stop("3", "Samsun Otogar", "103", 41.2, 36.2)
            ).filter {
                it.name.contains(query, ignoreCase = true) ||
                it.code.contains(query, ignoreCase = true)
            }
        }
    }

    fun onStopSelected(stop: Stop) {
        // Add to recent searches
        val currentRecent = _recentSearches.value.toMutableList()
        currentRecent.removeAll { it.id == stop.id }
        currentRecent.add(0, stop)
        if (currentRecent.size > 10) {
            currentRecent.removeAt(currentRecent.size - 1)
        }
        _recentSearches.value = currentRecent
    }

    fun toggleFavorite(stop: Stop) {
        // TODO: Implement favorite toggle
    }
}