import Testing
@testable import HumUpThereCore

@Suite("Aircraft filters")
struct AircraftFilterTests {
    private let lufthansa = makeTestRoute(airline: "Lufthansa", airlineIATA: "LH", airlineICAO: "DLH")

    @Test func emptyFilterAllowsEverything() {
        #expect(AircraftFilter().allows(makeTestAircraft()))
        #expect(!AircraftFilter().isActive)
        #expect(!AircraftFilter(airline: "   ", aircraftType: "\n").isActive)
    }

    @Test func airlineFilterMatchesNameCaseInsensitively() {
        let aircraft = makeTestAircraft(route: lufthansa)
        #expect(AircraftFilter(airline: "luf").allows(aircraft))
        #expect(AircraftFilter(airline: "Lufthansa").allows(aircraft))
        #expect(AircraftFilter(airline: "  lufthansa  ").allows(aircraft))
    }

    @Test func airlineFilterMatchesIataAndIcaoCodes() {
        let aircraft = makeTestAircraft(route: lufthansa)
        #expect(AircraftFilter(airline: "LH").allows(aircraft))
        #expect(AircraftFilter(airline: "dlh").allows(aircraft))
    }

    @Test func airlineFilterRejectsNonMatchingAirline() {
        let aircraft = makeTestAircraft(route: lufthansa)
        #expect(!AircraftFilter(airline: "British").allows(aircraft))
    }

    @Test func airlineFilterMatchesShortAirlineName() {
        let route = makeTestRoute(airline: "Scandinavian Airlines System", airlineIATA: "SK", airlineICAO: "SAS")
        let aircraft = makeTestAircraft(route: route)
        #expect(AircraftFilter(airline: "Scandinavian").allows(aircraft))
        #expect(!AircraftFilter(airline: "Ryanair").allows(aircraft))
    }

    @Test func airlineFilterKeepsAircraftWithUnknownAirline() {
        #expect(AircraftFilter(airline: "Lufthansa").allows(makeTestAircraft(route: nil)))
        let noName = makeTestRoute(airline: nil, airlineIATA: nil, airlineICAO: nil)
        #expect(AircraftFilter(airline: "Lufthansa").allows(makeTestAircraft(route: noName)))
    }

    @Test func airlineFilterHandlesCyrillicAndDiacritics() {
        let aeroflot = makeTestRoute(airline: "Аэрофлот", airlineIATA: "SU", airlineICAO: "AFL")
        #expect(AircraftFilter(airline: "аэрофлот").allows(makeTestAircraft(route: aeroflot)))
        #expect(AircraftFilter(airline: "АЭРОФЛОТ").allows(makeTestAircraft(route: aeroflot)))

        let argentinas = makeTestRoute(airline: "Aerolíneas Argentinas")
        #expect(AircraftFilter(airline: "aerolineas").allows(makeTestAircraft(route: argentinas)))
    }

    @Test func typeFilterMatchesSubstringCaseInsensitively() {
        #expect(AircraftFilter(aircraftType: "a320").allows(makeTestAircraft(typeCode: "A320")))
        #expect(AircraftFilter(aircraftType: "320").allows(makeTestAircraft(typeCode: "A320")))
        #expect(AircraftFilter(aircraftType: "b73").allows(makeTestAircraft(typeCode: "B738")))
        #expect(!AircraftFilter(aircraftType: "B738").allows(makeTestAircraft(typeCode: "A320")))
    }

    @Test func typeFilterKeepsAircraftWithUnknownType() {
        #expect(AircraftFilter(aircraftType: "A320").allows(makeTestAircraft(typeCode: nil)))
        #expect(AircraftFilter(aircraftType: "A320").allows(makeTestAircraft(typeCode: "")))
    }

    @Test func altitudeFilterUsesMetersAndKeepsUnknownAltitude() {
        #expect(AircraftFilter(maxAltitudeMeters: 1000).allows(makeTestAircraft(altitudeMeters: 1000)))
        #expect(!AircraftFilter(maxAltitudeMeters: 1000).allows(makeTestAircraft(altitudeMeters: 1001)))
        #expect(AircraftFilter(maxAltitudeMeters: 1000).allows(makeTestAircraft(altitudeMeters: nil)))
    }

    @Test func allFiltersAreCombined() {
        let aircraft = makeTestAircraft(typeCode: "A320", route: lufthansa, altitudeMeters: 3000)
        let matching = AircraftFilter(airline: "luf", aircraftType: "320", maxAltitudeMeters: 5000)
        #expect(matching.allows(aircraft))
        #expect(matching.isActive)

        #expect(!AircraftFilter(airline: "luf", aircraftType: "B738", maxAltitudeMeters: 5000).allows(aircraft))
        #expect(!AircraftFilter(airline: "rya", aircraftType: "320", maxAltitudeMeters: 5000).allows(aircraft))
        #expect(!AircraftFilter(airline: "luf", aircraftType: "320", maxAltitudeMeters: 2000).allows(aircraft))
    }
}
