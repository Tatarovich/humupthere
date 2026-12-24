import Testing
@testable import HumUpThereCore

@Suite("Weather visibility")
struct WeatherTests {
    @Test func cloudBaseEstimateFollowsThe125mRule() {
        #expect(abs((makeTestWeather(temperatureC: 10, dewpointC: -14).estimatedCloudBaseMeters ?? 0) - 3000) < 0.01)
    }

    @Test func cloudBaseEstimateIsClamped() {
        #expect(abs((makeTestWeather(temperatureC: 20, dewpointC: 20).estimatedCloudBaseMeters ?? 0) - 30) < 0.01)
        #expect(abs((makeTestWeather(temperatureC: 30, dewpointC: -30).estimatedCloudBaseMeters ?? 0) - 6000) < 0.01)
    }

    @Test func cloudBaseIsNilWithoutDataOrWithNegativeSpread() {
        #expect(makeTestWeather(temperatureC: nil, dewpointC: -14).estimatedCloudBaseMeters == nil)
        #expect(makeTestWeather(temperatureC: 10, dewpointC: 15).estimatedCloudBaseMeters == nil)
    }

    @Test func visibilityIsConvertedToKilometres() {
        #expect(abs((makeTestWeather(visibilityMeters: 15_000).visibilityKm ?? 0) - 15) < 0.001)
        #expect(makeTestWeather(visibilityMeters: nil).visibilityKm == nil)
    }

    @Test func unknownDayStateGivesUnknownVerdict() {
        #expect(makeTestWeather(isDay: nil).verdict(forAltitudeMeters: 1000) == .unknown)
    }

    @Test func nightVerdictWinsOverOtherConditions() {
        #expect(makeTestWeather(cloudCover: 0, isDay: false).verdict(forAltitudeMeters: 1000) == .night)
    }

    @Test func lowVisibilityGivesHaze() {
        #expect(makeTestWeather(cloudCover: 0, visibilityMeters: 1999).verdict(forAltitudeMeters: 1000) == .haze)
        #expect(makeTestWeather(cloudCover: 0, visibilityMeters: 2000).verdict(forAltitudeMeters: 1000) == .clear)
    }

    @Test func cloudCoverThresholds() {
        #expect(makeTestWeather(cloudCover: 25).verdict(forAltitudeMeters: 1000) == .clear)
        #expect(makeTestWeather(cloudCover: 26).verdict(forAltitudeMeters: 1000) == .gaps)
        #expect(makeTestWeather(cloudCover: 60).verdict(forAltitudeMeters: 1000) == .gaps)
        #expect(makeTestWeather(cloudCover: 61).verdict(forAltitudeMeters: 3001) == .overcast)
    }

    @Test func overcastSeesOnlyAircraftBelowCloudBase() {
        let below = makeTestWeather(temperatureC: 10, dewpointC: -14, cloudCover: 80)
        #expect(below.verdict(forAltitudeMeters: 3000) == .belowClouds)
        #expect(below.verdict(forAltitudeMeters: 3001) == .overcast)
        #expect(below.verdict(forAltitudeMeters: nil) == .overcast)
    }

    @Test func missingCloudCoverBehavesAsClearSky() {
        #expect(makeTestWeather(cloudCover: nil).verdict(forAltitudeMeters: 1000) == .clear)
    }

    @Test func visibilityVerdictFlags() {
        #expect(VisibilityVerdict.clear.isVisible)
        #expect(VisibilityVerdict.gaps.isVisible)
        #expect(VisibilityVerdict.belowClouds.isVisible)
        #expect(!VisibilityVerdict.overcast.isVisible)
        #expect(!VisibilityVerdict.haze.isVisible)
        #expect(!VisibilityVerdict.night.isVisible)
        #expect(!VisibilityVerdict.unknown.isVisible)
    }
}
