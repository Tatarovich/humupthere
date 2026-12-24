import Testing
@testable import HumUpThereCore

@Suite("Aircraft model")
struct AircraftTests {
    @Test func displayNamePrefersCallsignThenRegistrationThenHex() {
        #expect(makeTestAircraft(callsign: "DLH123", registration: "D-AILU").displayName == "DLH123")
        #expect(makeTestAircraft(callsign: nil, registration: "D-AILU").displayName == "D-AILU")
        #expect(makeTestAircraft(id: "abc123", callsign: nil, registration: nil).displayName == "ABC123")
    }

    @Test func unitConversions() {
        let aircraft = makeTestAircraft(altitudeMeters: 10_000, speedKmh: 800)
        #expect(abs((aircraft.altitudeMeters ?? 0) - 10_000) < 0.01)
        #expect(abs((aircraft.speedKmh ?? 0) - 800) < 0.01)
    }

    @Test func climbStateThresholds() {
        #expect(makeTestAircraft(verticalRateFpm: 151).climbState == .climbing)
        #expect(makeTestAircraft(verticalRateFpm: 150).climbState == .level)
        #expect(makeTestAircraft(verticalRateFpm: -150).climbState == .level)
        #expect(makeTestAircraft(verticalRateFpm: -151).climbState == .descending)
        #expect(makeTestAircraft(verticalRateFpm: nil).climbState == .unknown)
    }

    @Test func hoursToDestinationUsesGreatCircleDistance() {
        let destination = makeTestAirport(iata: "AAA", latitude: 0, longitude: 5)
        let route = makeTestRoute(destination: destination)
        let aircraft = makeTestAircraft(route: route, speedKmh: 600)

        let distance = Geo.distanceKm(0, 0, 0, 5)
        #expect(abs((aircraft.distanceToDestinationKm ?? 0) - distance) < 1e-6)
        #expect(abs((aircraft.hoursToDestination ?? 0) - distance / 600) < 1e-6)
    }

    @Test func hoursToDestinationIsNilOnGround() {
        let destination = makeTestAirport(iata: "AAA", latitude: 0, longitude: 5)
        let aircraft = makeTestAircraft(route: makeTestRoute(destination: destination), onGround: true)
        #expect(aircraft.hoursToDestination == nil)
    }

    @Test func hoursToDestinationRequiresCruiseSpeed() {
        let destination = makeTestAirport(iata: "AAA", latitude: 0, longitude: 5)
        let route = makeTestRoute(destination: destination)

        #expect(makeTestAircraft(route: route, speedKmh: 499).hoursToDestination == nil)
        #expect(makeTestAircraft(route: route, speedKmh: 500).hoursToDestination != nil)
    }

    @Test func hoursToDestinationNeedsDestinationCoordinates() {
        let aircraft = makeTestAircraft(route: makeTestRoute())
        #expect(aircraft.distanceToDestinationKm == nil)
        #expect(aircraft.hoursToDestination == nil)
    }

    @Test func hoursToDestinationRejectsEstimatesOver24Hours() {
        let destination = makeTestAirport(iata: "AAA", latitude: 0, longitude: 180)
        let aircraft = makeTestAircraft(route: makeTestRoute(destination: destination), speedKmh: 600)
        #expect(aircraft.hoursToDestination == nil)
    }

    @Test func altitudeTextShowsGroundState() {
        let format = DisplayFormat(language: "ru")
        #expect(makeTestAircraft(onGround: true).altitudeText(format) == "на земле")
        #expect(makeTestAircraft(altitudeMeters: nil).altitudeText(format) == "высота н/д")
    }
}
