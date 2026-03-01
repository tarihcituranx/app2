package com.samsuntransit.app.data.local.entity

import androidx.room.Entity
import androidx.room.Fts4
import androidx.room.PrimaryKey

@Entity(tableName = "stops")
data class StopEntity(
    @PrimaryKey
    val id: String,
    val name: String,
    val code: String,
    val latitude: Double,
    val longitude: Double,
    val description: String? = null
)

@Fts4(contentEntity = StopEntity::class)
@Entity(tableName = "stops_fts")
data class StopFtsEntity(
    val name: String,
    val code: String
)