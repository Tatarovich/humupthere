import Foundation

/// Одна запись истории в плоском виде для экспорта.
public struct HistoryCSVRow: Sendable, Equatable {
    public var firstSeen: Date
    public var lastSeen: Date
    public var hex: String
    public var callsign: String?
    public var registration: String?
    public var typeCode: String?
    public var airline: String?
    public var origin: String?
    public var destination: String?
    public var closestKm: Double
    public var minAltitudeMeters: Double?
    public var maxAltitudeMeters: Double?
    public var sightings: Int?

    public init(
        firstSeen: Date,
        lastSeen: Date,
        hex: String,
        callsign: String? = nil,
        registration: String? = nil,
        typeCode: String? = nil,
        airline: String? = nil,
        origin: String? = nil,
        destination: String? = nil,
        closestKm: Double,
        minAltitudeMeters: Double? = nil,
        maxAltitudeMeters: Double? = nil,
        sightings: Int? = nil
    ) {
        self.firstSeen = firstSeen
        self.lastSeen = lastSeen
        self.hex = hex
        self.callsign = callsign
        self.registration = registration
        self.typeCode = typeCode
        self.airline = airline
        self.origin = origin
        self.destination = destination
        self.closestKm = closestKm
        self.minAltitudeMeters = minAltitudeMeters
        self.maxAltitudeMeters = maxAltitudeMeters
        self.sightings = sightings
    }
}

/// Формирует CSV истории пролётов по RFC 4180: поля с запятой, кавычкой или переводом
/// строки берутся в кавычки, кавычки внутри удваиваются. В начале стоит BOM — без него
/// Excel на Windows не понимает UTF-8 с кириллицей.
public enum HistoryCSV {
    public static let delimiter = ","
    public static let bom = "\u{FEFF}"

    public static func make(
        rows: [HistoryCSVRow],
        russian: Bool,
        timeZone: TimeZone = .current
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        func date(_ date: Date) -> String {
            formatter.string(from: date)
        }

        func meters(_ value: Double?) -> String {
            guard let value else { return "" }
            return String(Int(value.rounded()))
        }

        func number(_ value: Double) -> String {
            String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), value)
        }

        let columns = russian
            ? ["Время первого появления", "Последний раз", "ICAO24", "Позывной", "Регистрация",
               "Тип", "Авиакомпания", "Откуда", "Куда", "Ближе всего, км", "Высота мин, м",
               "Высота макс, м", "Встречи"]
            : ["First seen", "Last seen", "ICAO24", "Callsign", "Registration", "Type",
               "Airline", "From", "To", "Closest, km", "Min altitude, m", "Max altitude, m",
               "Sightings"]

        var lines: [String] = [columns.map(escape).joined(separator: delimiter)]
        lines.reserveCapacity(rows.count + 1)

        for row in rows {
            let fields = [
                date(row.firstSeen),
                date(row.lastSeen),
                row.hex.uppercased(),
                row.callsign ?? "",
                row.registration ?? "",
                row.typeCode ?? "",
                row.airline ?? "",
                row.origin ?? "",
                row.destination ?? "",
                number(row.closestKm),
                meters(row.minAltitudeMeters),
                meters(row.maxAltitudeMeters),
                row.sightings.map(String.init) ?? "",
            ]
            lines.append(fields.map(escape).joined(separator: delimiter))
        }

        // Строки разделяем CRLF — так требует RFC 4180 и ждёт Excel.
        return bom + lines.joined(separator: "\r\n") + "\r\n"
    }

    static func escape(_ field: String) -> String {
        guard field.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" })
        else {
            return field
        }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
