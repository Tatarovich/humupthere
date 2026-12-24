import Testing
@testable import HumUpThereCore

@Suite("New aircraft detection")
struct AircraftVisitTrackerTests {
    private let start = testDate(1_000_000)

    @Test func firstSightingIsFresh() {
        var tracker = AircraftVisitTracker()
        let aircraft = makeTestAircraft()
        let fresh = tracker.newAircraft(in: [aircraft], at: start)
        #expect(fresh.map(\.id) == [aircraft.id])
        #expect(tracker.trackedCount == 1)
    }

    @Test func seenAircraftIsNotFreshAgain() {
        var tracker = AircraftVisitTracker()
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        let fresh = tracker.newAircraft(in: [aircraft], at: addingSeconds(29 * 60, to: start))
        #expect(fresh.isEmpty)
    }

    @Test func aircraftReturnsAsFreshAfterThirtyMinutes() {
        var tracker = AircraftVisitTracker()
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        let fresh = tracker.newAircraft(in: [aircraft], at: addingSeconds(30 * 60, to: start))
        #expect(fresh.map(\.id) == [aircraft.id])
    }

    @Test func briefDisappearanceDoesNotMakeAircraftNew() {
        var tracker = AircraftVisitTracker()
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        #expect(tracker.newAircraft(in: [], at: addingSeconds(15 * 60, to: start)).isEmpty)
        #expect(tracker.newAircraft(in: [aircraft], at: addingSeconds(16 * 60, to: start)).isEmpty)
    }

    @Test func unknownAircraftAmongKnownIsFresh() {
        var tracker = AircraftVisitTracker()
        let known = makeTestAircraft(id: "aaa111")
        let unknown = makeTestAircraft(id: "bbb222")
        _ = tracker.newAircraft(in: [known], at: start)
        let fresh = tracker.newAircraft(in: [known, unknown], at: addingSeconds(60, to: start))
        #expect(fresh.map(\.id) == [unknown.id])
    }

    @Test func resetForgetsEverything() {
        var tracker = AircraftVisitTracker()
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        tracker.reset()
        #expect(tracker.trackedCount == 0)
        #expect(tracker.newAircraft(in: [aircraft], at: addingSeconds(60, to: start)).map(\.id) == [aircraft.id])
    }

    @Test func oldEntriesArePruned() {
        var tracker = AircraftVisitTracker(memory: 60)
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        _ = tracker.newAircraft(in: [], at: addingSeconds(121, to: start))
        #expect(tracker.trackedCount == 0)
    }

    @Test func entriesWithinDoubleMemoryAreKept() {
        var tracker = AircraftVisitTracker(memory: 60)
        let aircraft = makeTestAircraft()
        _ = tracker.newAircraft(in: [aircraft], at: start)
        _ = tracker.newAircraft(in: [], at: addingSeconds(119, to: start))
        #expect(tracker.trackedCount == 1)
    }
}
