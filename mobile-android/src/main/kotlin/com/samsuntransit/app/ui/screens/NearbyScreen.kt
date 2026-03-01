package com.samsuntransit.app.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.samsuntransit.app.ui.components.NearbyStopItem
import com.samsuntransit.app.ui.viewmodel.NearbyViewModel
import androidx.lifecycle.viewmodel.compose.viewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NearbyScreen(
    viewModel: NearbyViewModel = viewModel()
) {
    val nearbyStops by viewModel.nearbyStops.collectAsState()
    val isLoading by viewModel.isLoading.collectAsState()
    val errorMessage by viewModel.errorMessage.collectAsState()
    val hasLocationPermission by viewModel.hasLocationPermission.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Yakınımdaki Duraklar",
                style = MaterialTheme.typography.headlineSmall
            )
            IconButton(onClick = { viewModel.refreshLocation() }) {
                Icon(Icons.Default.Refresh, contentDescription = "Yenile")
            }
        }

        Spacer(modifier = Modifier.height(8.dp))

        if (!hasLocationPermission) {
            LocationPermissionCard(
                onRequestPermission = { viewModel.requestLocationPermission() }
            )
        } else if (isLoading) {
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator()
            }
        } else if (errorMessage != null) {
            ErrorCard(message = errorMessage!!) {
                viewModel.refreshLocation()
            }
        } else if (nearbyStops.isEmpty()) {
            EmptyNearbyCard()
        } else {
            LazyColumn {
                items(nearbyStops) { stopWithDistance ->
                    NearbyStopItem(
                        stopWithDistance = stopWithDistance,
                        onClick = { viewModel.onStopSelected(stopWithDistance.stop) },
                        onFavoriteClick = { viewModel.toggleFavorite(stopWithDistance.stop) }
                    )
                }
            }
        }
    }
}

@Composable
private fun LocationPermissionCard(
    onRequestPermission: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 8.dp),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.primaryContainer
        )
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Icon(
                imageVector = Icons.Default.LocationOn,
                contentDescription = null,
                modifier = Modifier.size(48.dp),
                tint = MaterialTheme.colorScheme.primary
            )
            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = "Konum izni gerekli",
                style = MaterialTheme.typography.titleMedium
            )
            Text(
                text = "Yakınındaki durakları görmek için konum izni vermelisin.",
                style = MaterialTheme.typography.bodyMedium
            )
            Spacer(modifier = Modifier.height(16.dp))
            Button(onClick = onRequestPermission) {
                Text("İzin Ver")
            }
        }
    }
}

@Composable
private fun ErrorCard(
    message: String,
    onRetry: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 8.dp),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.errorContainer
        )
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = message,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onErrorContainer
            )
            Spacer(modifier = Modifier.height(8.dp))
            Button(onClick = onRetry) {
                Text("Tekrar Dene")
            }
        }
    }
}

@Composable
private fun EmptyNearbyCard() {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 8.dp)
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = "Yakında durak bulunamadı",
                style = MaterialTheme.typography.bodyLarge
            )
            Text(
                text = "Konumunuzu kontrol edin veya daha geniş bir arama yapın.",
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}