import Foundation
@testable import HumUpThereCore

func makeTestAirport(
    iata: String = "SVO",
    municipality: String? = "Moscow",
    latitude: Double? = nil,
    longitude: Double? = nil
) -> Airport {
    Airport(
        iata: iata,
        icao: nil,
        name: nil,
        municipality: municipality,
        country: nil,
        countryISO: nil,
        latitude: latitude,
        longitude: longitude
    )
}

func makeTestRoute(
    airline: String? = "Lufthansa",
    airlineIATA: String? = "LH",
    airlineICAO: String? = "DLH",
    airlineCountryISO: String? = "DE",
    origin: Airport = makeTestAirport(iata: "FRA", municipality: "Frankfurt"),
    destination: Airport = makeTestAirport(iata: "SVO", municipality: "Moscow")
) -> FlightRoute {
    FlightRoute(
        callsign: "DLH123",
        callsignIATA: nil,
        airline: airline,
        airlineICAO: airlineICAO,
        airlineIATA: airlineIATA,
        airlineCountryISO: airlineCountryISO,
        airlineCountry: "Germany",
        origin: origin,
        destination: destination,
        fetchedAt: Date(timeIntervalSince1970: 0)
    )
}

func makeTestAircraft(
    id: String = "abc123",
    callsign: String? = "DLH123",
    registration: String? = "D-AILU",
    typeCode: String? = "A320",
    route: FlightRoute? = nil,
    altitudeMeters: Double? = 10_000,
    speedKmh: Double? = 800,
    verticalRateFpm: Double? = nil,
    onGround: Bool = false,
    lat: Double = 0,
    lon: Double = 0,
    distanceKm: Double = 10,
    bearingDeg: Double = 0
) -> Aircraft {
    Aircraft(
        id: id,
        callsign: callsign,
        registration: registration,
        typeCode: typeCode,
        route: route,
        altitudeFt: altitudeMeters.map { $0 / 0.3048 },
        groundSpeedKt: speedKmh.map { $0 / 1.852 },
        trackDeg: nil,
        verticalRateFpm: verticalRateFpm,
        squawk: nil,
        onGround: onGround,
        lat: lat,
        lon: lon,
        distanceKm: distanceKm,
        bearingDeg: bearingDeg
    )
}

func parseGeocoding(_ json: String) throws -> [CitySearchResult] {
    try GeocodingClient.parse(Data(json.utf8))
}

func testDate(_ seconds: Double) -> Date {
    Date(timeIntervalSince1970: seconds)
}

func addingSeconds(_ seconds: Double, to date: Date) -> Date {
    date.addingTimeInterval(seconds)
}

func testTimeZone(_ secondsFromGMT: Int) -> TimeZone {
    TimeZone(secondsFromGMT: secondsFromGMT) ?? TimeZone(identifier: "UTC")!
}

func splitCSVLines(_ text: String) -> [String] {
    text.components(separatedBy: "\r\n")
}

func splitCSVCells(_ text: String) -> [String] {
    text.components(separatedBy: ",")
}

func makeTestWeather(
    temperatureC: Double? = 10,
    dewpointC: Double? = -14,
    cloudCover: Int? = 0,
    visibilityMeters: Double? = 15_000,
    isDay: Bool? = true
) -> WeatherSnapshot {
    WeatherSnapshot(
        fetchedAt: Date(timeIntervalSince1970: 0),
        temperatureC: temperatureC,
        dewpointC: dewpointC,
        cloudCover: cloudCover,
        cloudCoverLow: nil,
        cloudCoverMid: nil,
        cloudCoverHigh: nil,
        visibilityMeters: visibilityMeters,
        windSpeedKmh: nil,
        windDirectionDeg: nil,
        isDay: isDay,
        weatherCode: nil
    )
}
