import EventKit
import Foundation
import Ontology

struct CalendarEventSummary: Encodable {
    var identifier: String?
    var name: String?
    var calendar: String?
    var startDate: DateTime?
    var endDate: DateTime?
    var location: String?
    var url: URL?

    init(_ event: EKEvent) {
        self.identifier = event.eventIdentifier
        self.name = event.title
        self.calendar = event.calendar?.title
        self.startDate = DateTime(event.startDate, timeZone: event.timeZone)
        self.endDate = DateTime(event.endDate, timeZone: event.timeZone)
        self.location = event.location
        self.url = event.url
    }
}

struct CalendarEventDetails: Encodable {
    var identifier: String?
    var calendarItemIdentifier: String?
    var name: String?
    var calendar: String?
    var startDate: DateTime?
    var endDate: DateTime?
    var location: String?
    var url: URL?
    var notes: String?
    var isAllDay: Bool?
    var timeZone: String?
    var status: String?
    var availability: String?
    var organizer: ParticipantDetails?
    var attendees: [ParticipantDetails]?
    var alarms: [AlarmDetails]?
    var recurrenceRules: [RecurrenceRuleDetails]?
    var hasAttendees: Bool?
    var hasAlarms: Bool?
    var hasRecurrenceRules: Bool?

    init(_ event: EKEvent) {
        self.identifier = event.eventIdentifier
        self.calendarItemIdentifier = event.calendarItemIdentifier
        self.name = event.title
        self.calendar = event.calendar?.title
        self.startDate = DateTime(event.startDate, timeZone: event.timeZone)
        self.endDate = DateTime(event.endDate, timeZone: event.timeZone)
        self.location = event.location
        self.url = event.url
        self.notes = event.notes
        self.isAllDay = event.isAllDay
        self.timeZone = event.timeZone?.identifier
        self.status = event.status.stringValue
        self.availability = event.availability.stringValue
        self.organizer = event.organizer.map { ParticipantDetails($0) }
        self.attendees = event.attendees?.map { ParticipantDetails($0) }
        self.alarms = event.alarms?.map { AlarmDetails($0) }
        self.recurrenceRules = event.recurrenceRules?.map { RecurrenceRuleDetails($0) }
        self.hasAttendees = event.hasAttendees
        self.hasAlarms = event.hasAlarms
        self.hasRecurrenceRules = event.hasRecurrenceRules
    }
}

struct ParticipantDetails: Encodable {
    var name: String?
    var url: URL?
    var role: String?
    var status: String?
    var type: String?
    var isCurrentUser: Bool?

    init(_ participant: EKParticipant) {
        self.name = participant.name
        self.url = participant.url
        self.role = participant.participantRole.stringValue
        self.status = participant.participantStatus.stringValue
        self.type = participant.participantType.stringValue
        self.isCurrentUser = participant.isCurrentUser
    }
}

struct AlarmDetails: Encodable {
    struct AlarmLocation: Encodable {
        var title: String?
        var latitude: Double?
        var longitude: Double?
        var radius: Double?
    }

    var type: String
    var absoluteDate: DateTime?
    var relativeOffset: Double?
    var proximity: String?
    var location: AlarmLocation?
    var emailAddress: String?
    var soundName: String?
    var url: URL?

    init(_ alarm: EKAlarm) {
        if let absoluteDate = alarm.absoluteDate {
            self.type = "absolute"
            self.absoluteDate = DateTime(absoluteDate)
        } else if alarm.structuredLocation != nil {
            self.type = "proximity"
        } else {
            self.type = "relative"
        }

        if alarm.absoluteDate == nil {
            self.relativeOffset = alarm.relativeOffset
        }

        if alarm.proximity != .none {
            self.proximity = alarm.proximity.stringValue
        }

        if let structuredLocation = alarm.structuredLocation {
            let geo = structuredLocation.geoLocation?.coordinate
            self.location = AlarmLocation(
                title: structuredLocation.title,
                latitude: geo?.latitude,
                longitude: geo?.longitude,
                radius: structuredLocation.radius
            )
        }

        self.emailAddress = alarm.emailAddress
        self.soundName = alarm.soundName
        self.url = alarm.url
    }
}

struct RecurrenceRuleDetails: Encodable {
    struct RecurrenceEndDetails: Encodable {
        var endDate: DateTime?
        var occurrenceCount: Int?
    }

    struct RecurrenceDayOfWeekDetails: Encodable {
        var day: String
        var weekNumber: Int?
    }

    var frequency: String
    var interval: Int
    var end: RecurrenceEndDetails?
    var daysOfWeek: [RecurrenceDayOfWeekDetails]?
    var daysOfMonth: [Int]?
    var daysOfYear: [Int]?
    var weeksOfYear: [Int]?
    var monthsOfYear: [Int]?
    var setPositions: [Int]?

    init(_ rule: EKRecurrenceRule) {
        self.frequency = rule.frequency.stringValue
        self.interval = rule.interval

        if let recurrenceEnd = rule.recurrenceEnd {
            self.end = RecurrenceEndDetails(
                endDate: recurrenceEnd.endDate.map { DateTime($0) },
                occurrenceCount: recurrenceEnd.occurrenceCount > 0
                    ? recurrenceEnd.occurrenceCount
                    : nil
            )
        }

        self.daysOfWeek = rule.daysOfTheWeek?.map {
            RecurrenceDayOfWeekDetails(
                day: $0.dayOfTheWeek.stringValue,
                weekNumber: $0.weekNumber != 0 ? $0.weekNumber : nil
            )
        }

        self.daysOfMonth = rule.daysOfTheMonth?.map { $0.intValue }
        self.daysOfYear = rule.daysOfTheYear?.map { $0.intValue }
        self.weeksOfYear = rule.weeksOfTheYear?.map { $0.intValue }
        self.monthsOfYear = rule.monthsOfTheYear?.map { $0.intValue }
        self.setPositions = rule.setPositions?.map { $0.intValue }
    }
}
