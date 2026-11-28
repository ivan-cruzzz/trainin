import Foundation
import AtletCore
import SwiftData

@Model
final class SleepRecord {
    /// День подъёма (ночь N–N+1 хранится по дате утреннего подъёма).
    var nightDate: Date
    var bedTime: Date?
    var wakeTime: Date?
    var durationHours: Double
    var source: SleepSource
    /// 1–5, только для ручных записей.
    var quality: Int?

    init(
        nightDate: Date,
        bedTime: Date?,
        wakeTime: Date?,
        durationHours: Double,
        source: SleepSource,
        quality: Int?
    ) {
        self.nightDate = nightDate
        self.bedTime = bedTime
        self.wakeTime = wakeTime
        self.durationHours = durationHours
        self.source = source
        self.quality = quality
    }
}

@Model
final class BodyMeasurement {
    var date: Date
    var type: MeasurementType
    var value: Double
    var source: MeasurementSource

    init(date: Date, type: MeasurementType, value: Double, source: MeasurementSource) {
        self.date = date
        self.type = type
        self.value = value
        self.source = source
    }
}
