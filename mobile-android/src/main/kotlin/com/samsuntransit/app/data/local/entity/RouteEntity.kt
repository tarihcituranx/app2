package com.samsuntransit.app.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "routes")
data class RouteEntity(
    @PrimaryKey
    val id: String,
    val shortName: String,
    val longName: String,
    val color: String? = null,
    val textColor: String? = null
)