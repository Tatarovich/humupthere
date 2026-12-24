import Testing
@testable import HumUpThereCore

@Suite("Source merging")
struct ADSBClientMergeTests {
    @Test func richAdsbDataWinsForDuplicates() {
        let adsb = makeTestAircraft(
            id: "abc123", callsign: "DLH123", registration: "D-AILU", typeCode: "A320",
            altitudeMeters: 10_000, speedKmh: 800
        )
        let openSky = makeTestAircraft(
            id: "ABC123", callsign: "DLH123", registration: nil, typeCode: nil,
            altitudeMeters: 10_100, speedKmh: 790
        )

        let merged = ADSBClient.merge(adsb: [adsb], openSky: [openSky])

        #expect(merged.count == 1)
        let item = merged[0]
        #expect(item.id == "abc123")
        #expect(item.registration == "D-AILU")
        #expect(item.typeCode == "A320")
        #expect(item.altitudeMeters == 10_000)
        #expect(item.speedKmh == 800)
    }

    @Test func missingFieldsAreFilledFromOpenSky() {
        let adsb = makeTestAircraft(
            id: "abc123", callsign: nil, registration: nil, typeCode: nil,
            altitudeMeters: nil, speedKmh: nil, verticalRateFpm: nil
        )
        let openSky = makeTestAircraft(
            id: "abc123", callsign: "DLH456", registration: "D-ABC", typeCode: "B738",
            altitudeMeters: 12_000, speedKmh: 900, verticalRateFpm: -500
        )

        let merged = ADSBClient.merge(adsb: [adsb], openSky: [openSky])

        #expect(merged.count == 1)
        let item = merged[0]
        #expect(item.callsign == "DLH456")
        #expect(item.registration == "D-ABC")
        #expect(item.typeCode == "B738")
        #expect(item.altitudeMeters == 12_000)
        #expect(item.speedKmh == 900)
        #expect(item.verticalRateFpm == -500)
    }

    @Test func uniqueAircraftFromBothSourcesAreKept() {
        let adsb = makeTestAircraft(id: "aaa111", callsign: "AAL1")
        let openSky = makeTestAircraft(id: "bbb222", callsign: "UAL2")

        let merged = ADSBClient.merge(adsb: [adsb], openSky: [openSky])

        #expect(merged.count == 2)
        #expect(Set(merged.map(\.id)) == ["aaa111", "bbb222"])
    }

    @Test func matchingIsCaseInsensitive() {
        let adsb = makeTestAircraft(id: "ABC123", callsign: nil)
        let openSky = makeTestAircraft(id: "abc123", callsign: "DLH789")

        let merged = ADSBClient.merge(adsb: [adsb], openSky: [openSky])

        #expect(merged.count == 1)
        #expect(merged[0].callsign == "DLH789")
    }

    @Test func duplicatesInsideOneSourceAreCollapsed() {
        let first = makeTestAircraft(id: "aaa111", callsign: "AAL1")
        let duplicate = makeTestAircraft(id: "AAA111", callsign: "AAL2")
        let unique = makeTestAircraft(id: "bbb222", callsign: "UAL2")

        let merged = ADSBClient.merge(adsb: [first, duplicate], openSky: [unique])

        #expect(merged.count == 2)
        #expect(merged.first { $0.id.lowercased() == "aaa111" }?.callsign == "AAL1")
    }

    @Test func mergePreservesOrderOfAdsbThenOpenSkyOnly() {
        let adsb = [makeTestAircraft(id: "a1"), makeTestAircraft(id: "a2")]
        let openSky = [makeTestAircraft(id: "o1")]

        let merged = ADSBClient.merge(adsb: adsb, openSky: openSky)

        #expect(merged.map(\.id) == ["a1", "a2", "o1"])
    }

    @Test func mergedSourceHasHumanReadableName() {
        #expect(ADSBSource.merged.rawValue == "adsb.lol + OpenSky")
    }
}
