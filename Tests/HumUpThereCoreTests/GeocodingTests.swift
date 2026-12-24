import Testing
@testable import HumUpThereCore

@Suite("City geocoding")
struct GeocodingTests {
    private let sample = """
    {
      "results": [
        {
          "id": 524901,
          "name": "Москва",
          "latitude": 55.75204,
          "longitude": 37.61781,
          "country_code": "ru",
          "country": "Россия",
          "admin1": "Москва",
          "population": 10381222
        },
        {
          "id": 5601538,
          "name": "Москва",
          "latitude": 46.73239,
          "longitude": -117.00017,
          "country_code": "us",
          "country": "США",
          "admin1": "Айдахо",
          "population": 25060
        }
      ]
    }
    """

    @Test func parserReadsCoordinatesAndLabels() throws {
        let results = try parseGeocoding(sample)
        #expect(results.count == 2)

        let first = try #require(results.first)
        #expect(first.id == 524901)
        #expect(first.name == "Москва")
        #expect(abs(first.latitude - 55.75204) < 1e-9)
        #expect(abs(first.longitude - 37.61781) < 1e-9)
        #expect(first.countryCode == "RU")
        #expect(first.population == 10381222)

        let second = try #require(results.last)
        #expect(abs(second.longitude + 117.00017) < 1e-9)
        #expect(second.countryCode == "US")
        #expect(second.admin1 == "Айдахо")
    }

    @Test func subtitleDoesNotRepeatCityNameAsRegion() {
        let moscow = CitySearchResult(
            id: 1, name: "Москва", admin1: "Москва", country: "Россия", latitude: 55.75, longitude: 37.61
        )
        #expect(moscow.subtitle == "Россия")
        #expect(moscow.displayName == "Москва, Россия")

        let london = CitySearchResult(
            id: 2, name: "London", admin1: "Ontario", country: "Canada", latitude: 42.98, longitude: -81.23
        )
        #expect(london.displayName == "London, Ontario, Canada")
    }

    @Test func displayNameWithoutSubtitle() {
        let city = CitySearchResult(id: 3, name: "Nowhere", latitude: 0, longitude: 0)
        #expect(city.displayName == "Nowhere")
    }

    @Test func missingResultsKeyMeansNoMatches() throws {
        #expect(try parseGeocoding("{\"generationtime_ms\":0.1}").isEmpty)
    }

    @Test func entriesWithoutCoordinatesAreSkipped() throws {
        let json = """
        {"results":[{"id":1,"name":"X","latitude":10},{"id":2,"name":"Y","latitude":10,"longitude":20}]}
        """
        let results = try parseGeocoding(json)
        #expect(results.map(\.id) == [2])
    }

    @Test func malformedJSONThrows() {
        #expect(throws: GeocodingError.self) {
            try parseGeocoding("not json")
        }
    }

    @Test func emptyQueryReturnsNoResultsWithoutNetwork() async throws {
        let results = try await GeocodingClient().search(name: "   ", language: "ru")
        #expect(results.isEmpty)
    }
}
