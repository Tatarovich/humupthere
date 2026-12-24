import Testing
@testable import HumUpThereCore

@Suite("History CSV export")
struct HistoryCSVTests {
    private let utc = testTimeZone(0)
    private let first = testDate(1_800_000_000)
    private let last = testDate(1_800_000_600)

    private func sample(
        callsign: String? = "DLH123",
        origin: String? = "FRA Frankfurt",
        destination: String? = "SVO Moscow",
        sightings: Int? = 3
    ) -> HistoryCSVRow {
        HistoryCSVRow(
            firstSeen: first,
            lastSeen: last,
            hex: "abc123",
            callsign: callsign,
            registration: "D-AILU",
            typeCode: "A320",
            airline: "Lufthansa",
            origin: origin,
            destination: destination,
            closestKm: 12.34,
            minAltitudeMeters: 9_800.4,
            maxAltitudeMeters: 10_675.6,
            sightings: sightings
        )
    }

    @Test func russianAndEnglishHeaders() {
        let ru = HistoryCSV.make(rows: [], russian: true, timeZone: utc)
        let en = HistoryCSV.make(rows: [], russian: false, timeZone: utc)
        #expect(ru.hasPrefix(HistoryCSV.bom + "Время первого появления,"))
        #expect(ru.contains("Ближе всего, км"))
        #expect(en.hasPrefix(HistoryCSV.bom + "First seen,"))
        #expect(en.contains("Closest, km"))
        #expect(en.contains("Sightings"))
    }

    @Test func emptyHistoryStillProducesHeaderWithBom() {
        let csv = HistoryCSV.make(rows: [], russian: false, timeZone: utc)
        #expect(csv.hasPrefix(HistoryCSV.bom))
        #expect(csv.hasSuffix("\r\n"))
        #expect(splitCSVLines(csv).count == 2)
    }

    @Test func rowFieldsAreFormatted() {
        let csv = HistoryCSV.make(rows: [sample()], russian: false, timeZone: utc)
        let lines = splitCSVLines(csv)
        #expect(lines.count == 3)
        let cells = splitCSVCells(lines[1])
        #expect(cells.count == 13)
        #expect(cells[0] == "2027-01-15 08:00:00")
        #expect(cells[1] == "2027-01-15 08:10:00")
        #expect(cells[2] == "ABC123")
        #expect(cells[3] == "DLH123")
        #expect(cells[4] == "D-AILU")
        #expect(cells[5] == "A320")
        #expect(cells[6] == "Lufthansa")
        #expect(cells[7] == "FRA Frankfurt")
        #expect(cells[8] == "SVO Moscow")
        #expect(cells[9] == "12.3")
        #expect(cells[10] == "9800")
        #expect(cells[11] == "10676")
        #expect(cells[12] == "3")
    }

    @Test func missingOptionalValuesBecomeEmptyCells() {
        let row = HistoryCSVRow(
            firstSeen: first, lastSeen: last, hex: "aaaaaa",
            closestKm: 3.5
        )
        let csv = HistoryCSV.make(rows: [row], russian: false, timeZone: utc)
        let cells = splitCSVCells(splitCSVLines(csv)[1])
        #expect(cells.count == 13)
        #expect(cells[3].isEmpty)
        #expect(cells[4].isEmpty)
        #expect(cells[5].isEmpty)
        #expect(cells[6].isEmpty)
        #expect(cells[7].isEmpty)
        #expect(cells[8].isEmpty)
        #expect(cells[10].isEmpty)
        #expect(cells[11].isEmpty)
        #expect(cells[12].isEmpty)
        #expect(cells[9] == "3.5")
    }

    @Test func commasInFieldsAreQuoted() {
        let csv = HistoryCSV.make(
            rows: [sample(callsign: "DLH,123")], russian: false, timeZone: utc
        )
        let line = splitCSVLines(csv)[1]
        #expect(line.contains("\"DLH,123\""))
        #expect(line.contains(",FRA Frankfurt,SVO Moscow,"))
    }

    @Test func quotesAndNewlinesAreEscaped() {
        let csv = HistoryCSV.make(
            rows: [sample(callsign: "A\"B", origin: "Line1\nLine2")],
            russian: false, timeZone: utc
        )
        #expect(csv.contains("\"A\"\"B\""))
        #expect(csv.contains("\"Line1\nLine2\""))
    }

    @Test func timeZoneAffectsDateCells() {
        let moscow = testTimeZone(3 * 3600)
        let csv = HistoryCSV.make(rows: [sample()], russian: false, timeZone: moscow)
        let firstCell = splitCSVCells(splitCSVLines(csv)[1])[0]
        #expect(firstCell == "2027-01-15 11:00:00")
    }
}
