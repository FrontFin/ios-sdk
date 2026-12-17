/// Tracks whether the page answers a ping. Pure state with no timers: the view
/// controller calls ``tick()`` on a schedule and ``pong(id:)`` when a ping returns.
///
/// A page that blocks its main thread cannot answer. Its ping stays in flight,
/// so the next tick flags the page as unresponsive.
struct PageHeartbeat {
    enum Action: Equatable {
        /// Send a ping with this id and wait for the answer.
        case sendPing(id: Int)
        /// The last ping got no answer.
        case markUnresponsive
    }

    private var pingInFlight: Int?
    /// Only grows and never resets, so an id from an earlier start never matches.
    private var nextPingID = 0
    private var flaggedUnresponsive = false

    mutating func tick() -> Action {
        if pingInFlight != nil {
            flaggedUnresponsive = true
            return .markUnresponsive
        }
        let id = nextPingID
        nextPingID += 1
        pingInFlight = id
        return .sendPing(id: id)
    }

    /// A ping returned. Ignores an id that is not the ping in flight, such as a
    /// late reply from an old page. True only when the page was flagged, so the
    /// caller knows the page is responsive again.
    mutating func pong(id: Int) -> Bool {
        guard id == pingInFlight else {
            return false
        }
        let recovered = flaggedUnresponsive
        pingInFlight = nil
        flaggedUnresponsive = false
        return recovered
    }

    /// Starts on `loaded`. Stops when a new page commits or the session ends.
    private(set) var isStarted = false
    /// Link's scene (or the app) is in the background. A stop keeps this.
    private(set) var isPaused = false

    /// Starts the heartbeat with clean ping state. True when the caller should
    /// schedule a tick now.
    mutating func start() -> Bool {
        clearPing()
        isStarted = true
        return !isPaused
    }

    mutating func stop() {
        isStarted = false
        clearPing()
    }

    /// True when the caller must cancel the running tick. Ping and flag state
    /// stay as they are.
    mutating func pause() -> Bool {
        let mustCancel = isStarted && !isPaused
        isPaused = true
        return mustCancel
    }

    /// True when the caller should schedule a tick one full interval from now,
    /// so a ping from before the pause can return first. Ping and flag state
    /// stay as they are: a flagged page stays flagged until it answers.
    mutating func resume() -> Bool {
        let mustSchedule = isStarted && isPaused
        isPaused = false
        return mustSchedule
    }

    private mutating func clearPing() {
        pingInFlight = nil
        flaggedUnresponsive = false
    }
}
