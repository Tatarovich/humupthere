import Testing
@testable import HumUpThereCore

@Suite("Geo and formatting")
struct GeoAndFormattingTests {
    @Test func distanceSamePointIsZero() {
        #expect(abs(Geo.distanceKm(55.7558, 37.6173, 55.7558, 37.6173)) < 1e-9)
    }

    @Test func distanceOneDegreeAtEquator() {
        #expect(abs(Geo.distanceKm(0, 0, 0, 1) - 111.1949) < 0.01)
    }

    @Test func distanceIsSymmetric() {
        let forward = Geo.distanceKm(55.7558, 37.6173, 59.9343, 30.3351)
        let backward = Geo.distanceKm(59.9343, 30.3351, 55.7558, 37.6173)
        #expect(abs(forward - backward) < 1e-9)
    }

    @Test func bearingCardinalDirections() {
        #expect(abs(Geo.bearingDeg(0, 0, 1, 0)) < 1e-4)
        #expect(abs(Geo.bearingDeg(0, 0, 0, 1) - 90) < 1e-4)
        #expect(abs(Geo.bearingDeg(0, 0, -1, 0) - 180) < 1e-4)
        #expect(abs(Geo.bearingDeg(0, 0, 0, -1) - 270) < 1e-4)
    }

    @Test func compassPoints() {
        #expect(Geo.compass(0, russian: false) == "N")
        #expect(Geo.compass(22.5, russian: false) == "NNE")
        #expect(Geo.compass(90, russian: false) == "E")
        #expect(Geo.compass(180, russian: false) == "S")
        #expect(Geo.compass(270, russian: false) == "W")
        #expect(Geo.compass(-10, russian: false) == "N")
        #expect(Geo.compass(0, russian: true) == "С")
        #expect(Geo.compass(45, russian: true) == "СВ")
        #expect(Geo.compass(90, russian: true) == "В")
    }

    @Test func boundingBoxAtEquator() {
        let box = Geo.boundingBox(lat: 0, lon: 0, radiusKm: 111.32)
        #expect(abs(box.lamin + 1) < 1e-6)
        #expect(abs(box.lamax - 1) < 1e-6)
        #expect(abs(box.lomin + 1) < 1e-6)
        #expect(abs(box.lomax - 1) < 1e-6)
    }

    @Test func boundingBoxWidensLongitudeAtHighLatitude() {
        let box = Geo.boundingBox(lat: 60, lon: 30, radiusKm: 111.32)
        #expect(abs(box.lamin - 59) < 1e-6)
        #expect(abs(box.lamax - 61) < 1e-6)
        #expect(abs(box.lomin - 28) < 1e-3)
        #expect(abs(box.lomax - 32) < 1e-3)
    }

    @Test func displayFormatUsesLocalSeparatorsAndUnits() {
        let nbsp = "\u{00A0}"
        #expect(DisplayFormat(language: "ru").km(6.4) == "6,4\(nbsp)км")
        #expect(DisplayFormat(language: "en").km(6.4) == "6.4\(nbsp)km")
        #expect(DisplayFormat(language: "ru").kmh(780) == "780\(nbsp)км/ч")
        #expect(DisplayFormat(language: "en").kmh(780) == "780\(nbsp)km/h")
        #expect(DisplayFormat(language: "ru").meters(10_675) == "10\(nbsp)675\(nbsp)м")
        #expect(DisplayFormat(language: "en").meters(10_675) == "10,675\(nbsp)m")
    }

    @Test func displayFormatDuration() {
        #expect(DisplayFormat(language: "ru").duration(hours: 1.5) == "1 ч 30 мин")
        #expect(DisplayFormat(language: "en").duration(hours: 1.5) == "1 h 30 min")
        #expect(DisplayFormat(language: "ru").duration(hours: 0.75) == "45 мин")
        #expect(DisplayFormat(language: "en").duration(hours: 0.75) == "45 min")
    }

    @Test func unknownDisplayLanguageFallsBackToEnglish() {
        #expect(DisplayFormat(language: "de").language == "en")
    }
}
