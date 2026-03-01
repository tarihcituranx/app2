package com.samsuntransit.app.data.local.entity

import androidx.room.Entity
import androidx.room.Index

@Entity(
    tableName = "stop_times",
    primaryKeys = ["tripId", "stopId", "stopSequence"],
    indices = [
        Index(value = ["stopId"]),
        Index(value = ["tripId"])
    ]
)
data class StopTimeEntity(
    val tripId: String,
    val stopId: String,
    val stopSequence: Int,
    val arrivalTime: String,
    val departureTime: String
)