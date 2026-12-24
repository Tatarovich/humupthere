import Testing
@testable import HumUpThereCore

@Suite("Flight routes")
struct FlightRouteTests {
    @Test func shortAirlineStripsGenericSuffixes() {
        #expect(makeTestRoute(airline: "Scandinavian Airlines System").shortAirline == "Scandinavian")
        #expect(makeTestRoute(airline: "Swiss International Air Lines").shortAirline == "Swiss")
    }

    @Test func shortAirlineKeepsAirwaysAsPartOfTheName() {
        #expect(makeTestRoute(airline: "British Airways").shortAirline == "British Airways")
    }

    @Test func shortAirlineReturnsNilForMissingName() {
        #expect(makeTestRoute(airline: nil).shortAirline == nil)
        #expect(makeTestRoute(airline: "").shortAirline == nil)
    }

    @Test func airlineCountryCodeIsNormalizedAndValidated() {
        #expect(makeTestRoute(airlineCountryISO: "de").airlineCountryCode == "DE")
        #expect(makeTestRoute(airlineCountryISO: "DEU").airlineCountryCode == nil)
        #expect(makeTestRoute(airlineCountryISO: nil).airlineCountryCode == nil)
    }

    @Test func routeTitleContainsBothAirports() {
        let route = makeTestRoute(origin: makeTestAirport(iata: "FRA"), destination: makeTestAirport(iata: "SVO"))
        let title = route.title(russian: true)
        #expect(title.contains("FRA"))
        #expect(title.contains("SVO"))
        #expect(title.contains("→"))
    }
}
