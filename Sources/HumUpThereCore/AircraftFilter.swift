import Foundation

/// Пользовательский фильтр списка бортов: высота, авиакомпания и тип.
///
/// Неизвестные значения не отбрасываются: тип может прийти позже вместе с кэшем,
/// маршрут с авиакомпанией подгружается отдельным запросом, а высоту источник
/// отдаёт не всегда. Лучше показать такой борт, чем молча его потерять.
public struct AircraftFilter: Sendable, Equatable {
    /// Подстрока названия авиакомпании или её кода. Пустая строка — без ограничения.
    public var airline: String
    /// Подстрока кода типа борта. Пустая строка — без ограничения.
    public var aircraftType: String
    /// Верхняя граница высоты в метрах; `nil` — без ограничения.
    public var maxAltitudeMeters: Int?

    public init(
        airline: String = "",
        aircraftType: String = "",
        maxAltitudeMeters: Int? = nil
    ) {
        self.airline = airline
        self.aircraftType = aircraftType
        self.maxAltitudeMeters = maxAltitudeMeters
    }

    public var isActive: Bool {
        !normalize(airline).isEmpty
            || !normalize(aircraftType).isEmpty
            || maxAltitudeMeters != nil
    }

    /// Попадает ли борт в отфильтрованный список.
    public func allows(_ aircraft: Aircraft) -> Bool {
        if let limit = maxAltitudeMeters,
           let altitude = aircraft.altitudeMeters,
           altitude > Double(limit) {
            return false
        }

        let typeQuery = normalize(aircraftType)
        if !typeQuery.isEmpty {
            // Тип пока неизвестен — оставляем: он может уточниться из кэша.
            if let code = aircraft.typeCode, !code.isEmpty,
               !normalize(code).contains(typeQuery) {
                return false
            }
        }

        let airlineQuery = normalize(airline)
        if !airlineQuery.isEmpty {
            let candidates = airlineCandidates(for: aircraft)
            // Авиакомпании ещё нет в маршруте — не выбрасываем борт.
            if !candidates.isEmpty,
               !candidates.contains(where: { normalize($0).contains(airlineQuery) }) {
                return false
            }
        }

        return true
    }

    /// Названия и коды, по которым можно искать авиакомпанию.
    private func airlineCandidates(for aircraft: Aircraft) -> [String] {
        guard let route = aircraft.route else { return [] }
        return [route.airline, route.shortAirline, route.airlineIATA, route.airlineICAO]
            .compactMap { $0 }
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Регистр и диакритику не учитываем: «аэрофлот» должен найти «Аэрофлот».
    private func normalize(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(
                options: [.caseInsensitive, .diacriticInsensitive],
                locale: Locale(identifier: "en_US_POSIX")
            )
    }
}
