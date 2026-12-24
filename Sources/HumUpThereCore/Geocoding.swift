import Foundation

/// Один результат поиска города: координаты и подпись для выдачи.
public struct CitySearchResult: Identifiable, Hashable, Sendable {
    public let id: Int
    public let name: String
    public let admin1: String?
    public let country: String?
    public let countryCode: String?
    public let latitude: Double
    public let longitude: Double
    public let population: Int?

    public init(
        id: Int,
        name: String,
        admin1: String? = nil,
        country: String? = nil,
        countryCode: String? = nil,
        latitude: Double,
        longitude: Double,
        population: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.admin1 = admin1
        self.country = country
        self.countryCode = countryCode
        self.latitude = latitude
        self.longitude = longitude
        self.population = population
    }

    /// Регион и страна для подзаголовка: «Онтарио, Канада».
    /// Регион, совпадающий с названием города, не дублируем.
    public var subtitle: String {
        [admin1, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty && $0 != name }
            .joined(separator: ", ")
    }

    /// Полная подпись для выбранного места: «Лондон, Онтарио, Канада».
    public var displayName: String {
        subtitle.isEmpty ? name : "\(name), \(subtitle)"
    }
}

public enum GeocodingError: LocalizedError {
    case http(Int)
    case badResponse(String)

    public var errorDescription: String? {
        switch self {
        case let .http(code):
            return "Поиск города: источник вернул код \(code)"
        case let .badResponse(message):
            return "Поиск города: \(message)"
        }
    }
}

/// Поиск города по названию через бесплатное Open-Meteo Geocoding API (ключ не нужен).
public struct GeocodingClient: Sendable {
    private static let userAgent = "HumUpThere/0.1 (macOS; personal use)"

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    /// Возвращает до `limit` городов. Пустой запрос — пустой список, без сети.
    public func search(name: String, language: String, limit: Int = 5) async throws -> [CitySearchResult] {
        let query = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }

        var components = URLComponents()
        components.scheme = "https"
        components.host = "geocoding-api.open-meteo.com"
        components.path = "/v1/search"
        components.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: String(max(1, min(limit, 20)))),
            URLQueryItem(name: "language", value: language.lowercased().hasPrefix("ru") ? "ru" : "en"),
            URLQueryItem(name: "format", value: "json"),
        ]
        guard let url = components.url else {
            throw GeocodingError.badResponse("некорректный адрес запроса")
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeocodingError.badResponse("нет ответа по HTTP")
        }
        guard (200..<300).contains(http.statusCode) else {
            throw GeocodingError.http(http.statusCode)
        }
        return try Self.parse(data)
    }

    /// Разбор ответа Geocoding API. Если совпадений нет, ключа `results` в ответе нет.
    static func parse(_ data: Data) throws -> [CitySearchResult] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GeocodingError.badResponse("ответ не разобран")
        }
        guard let raw = root["results"] as? [[String: Any]] else { return [] }

        return raw.compactMap { item in
            guard
                let id = item["id"] as? Int,
                let name = item["name"] as? String,
                !name.isEmpty,
                let latitude = item["latitude"] as? Double,
                let longitude = item["longitude"] as? Double
            else {
                return nil
            }
            return CitySearchResult(
                id: id,
                name: name,
                admin1: item["admin1"] as? String,
                country: item["country"] as? String,
                countryCode: (item["country_code"] as? String)?.uppercased(),
                latitude: latitude,
                longitude: longitude,
                population: item["population"] as? Int
            )
        }
    }
}
