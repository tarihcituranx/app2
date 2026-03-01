package com.samsuntransit.app.data.local.entity

import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(
    tableName = "favorite_stops",
    foreignKeys = [
        ForeignKey(
            entity = StopEntity::class,
            parentColumns = ["id"],
            childColumns = ["stopId"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [Index(value = ["stopId"], unique = true)]
)
data class FavoriteStopEntity(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,
    val stopId: String,
    val addedAt: Long = System.currentTimeMillis()
)