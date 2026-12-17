import Testing

@testable import MeshLink

@Suite("Page heartbeat")
struct PageHeartbeatTests {
    @Test func firstTickSendsPing() {
        var heartbeat = PageHeartbeat()
        let action = heartbeat.tick()
        #expect(action == .sendPing(id: 0))
    }

    @Test func secondTickWithoutPongMarksUnresponsive() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        let action = heartbeat.tick()
        #expect(action == .markUnresponsive)
    }

    @Test func pongBetweenTicksKeepsPageResponsive() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        let recovered = heartbeat.pong(id: 0)
        let next = heartbeat.tick()
        #expect(!recovered)
        #expect(next == .sendPing(id: 1))
        _ = heartbeat.pong(id: 1)
        let afterThat = heartbeat.tick()
        #expect(afterThat == .sendPing(id: 2))
    }

    @Test func pongAfterFlaggedReportsRecoveryOnce() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        _ = heartbeat.tick()
        let first = heartbeat.pong(id: 0)
        let second = heartbeat.pong(id: 0)
        let next = heartbeat.tick()
        #expect(first)
        #expect(!second)
        #expect(next == .sendPing(id: 1))
    }

    @Test func stillBlockedPageStaysFlagged() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        let second = heartbeat.tick()
        let third = heartbeat.tick()
        #expect(second == .markUnresponsive)
        #expect(third == .markUnresponsive)
    }

    @Test func stopClearsPendingPing() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        heartbeat.stop()
        let action = heartbeat.tick()
        #expect(action == .sendPing(id: 1))
    }

    @Test func stopClearsFlag() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.tick()
        _ = heartbeat.tick()
        heartbeat.stop()
        let recovered = heartbeat.pong(id: 0)
        let next = heartbeat.tick()
        #expect(!recovered)
        #expect(next == .sendPing(id: 1))
    }

    // MARK: - Stale replies

    @Test func stalePongAfterRestartChangesNothing() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        let first = heartbeat.tick()
        heartbeat.stop()
        _ = heartbeat.start()
        let second = heartbeat.tick()
        let stale = heartbeat.pong(id: pingID(first))
        let next = heartbeat.tick()
        #expect(pingID(first) != pingID(second))
        #expect(!stale)
        #expect(next == .markUnresponsive)
    }

    @Test func stalePongDoesNotClearFlaggedPage() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        let first = heartbeat.tick()
        heartbeat.stop()
        _ = heartbeat.start()
        let second = heartbeat.tick()
        let flagged = heartbeat.tick()
        let stale = heartbeat.pong(id: pingID(first))
        let recovered = heartbeat.pong(id: pingID(second))
        #expect(flagged == .markUnresponsive)
        #expect(!stale)
        #expect(recovered)
    }

    @Test func matchingPongRecoversAndNextPingGetsNewID() {
        var heartbeat = PageHeartbeat()
        let first = heartbeat.tick()
        _ = heartbeat.tick()
        let recovered = heartbeat.pong(id: pingID(first))
        let next = heartbeat.tick()
        #expect(recovered)
        #expect(next != .markUnresponsive)
        #expect(pingID(next) != pingID(first))
    }

    private func pingID(_ action: PageHeartbeat.Action) -> Int {
        guard case .sendPing(let id) = action else {
            Issue.record("Expected sendPing, got \(action)")
            return -1
        }
        return id
    }

    // MARK: - Run and pause state

    @Test func startWhilePausedKeepsTickOffUntilResume() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.pause()
        let shouldSchedule = heartbeat.start()
        let resumed = heartbeat.resume()
        #expect(!shouldSchedule)
        #expect(resumed)
    }

    @Test func startWhileNotPausedSchedulesTick() {
        var heartbeat = PageHeartbeat()
        let shouldSchedule = heartbeat.start()
        #expect(shouldSchedule)
        #expect(heartbeat.isStarted)
    }

    @Test func pauseWhileStartedCancelsTickOnce() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        let first = heartbeat.pause()
        let second = heartbeat.pause()
        #expect(first)
        #expect(!second)
        #expect(heartbeat.isPaused)
    }

    @Test func resumeSchedulesTickOnce() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        _ = heartbeat.pause()
        let first = heartbeat.resume()
        let second = heartbeat.resume()
        #expect(first)
        #expect(!second)
        #expect(!heartbeat.isPaused)
    }

    @Test func pauseAndResumeWhileNotStartedDoNothing() {
        var heartbeat = PageHeartbeat()
        let paused = heartbeat.pause()
        let resumed = heartbeat.resume()
        #expect(!paused)
        #expect(!resumed)
    }

    @Test func pauseBeforeStartIsRemembered() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.pause()
        let shouldSchedule = heartbeat.start()
        #expect(!shouldSchedule)
        #expect(heartbeat.isPaused)
    }

    @Test func resumeBeforeStartClearsStalePause() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.pause()
        _ = heartbeat.resume()
        let shouldSchedule = heartbeat.start()
        #expect(shouldSchedule)
    }

    @Test func stopKeepsPauseAndResumeAfterStopDoesNothing() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        _ = heartbeat.pause()
        heartbeat.stop()
        #expect(!heartbeat.isStarted)
        #expect(heartbeat.isPaused)
        let resumed = heartbeat.resume()
        #expect(!resumed)
        #expect(!heartbeat.isPaused)
    }

    @Test func flaggedPageStaysFlaggedAcrossPauseAndResume() {
        var heartbeat = PageHeartbeat()
        _ = heartbeat.start()
        _ = heartbeat.tick()
        _ = heartbeat.tick()
        _ = heartbeat.pause()
        _ = heartbeat.resume()
        let recovered = heartbeat.pong(id: 0)
        #expect(recovered)
    }
}
