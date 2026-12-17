/// Tracks whether the page answers a ping. Pure state with no timers: the view
/// controller calls ``tick()`` on a schedule and ``pong()`` when a ping returns.
///
/// A page that blocks its main thread cannot answer. Its ping stays in flight,
/// so the next tick flags the page as unresponsive.
struct PageHeartbeat {
    enum Action {
        /// Send a ping and wait for the answer.
        case sendPing
        /// The last ping got no answer.
        case markUnresponsive
    }

    private var pingInFlight = false
    private var flaggedUnresponsive = false

    mutating func tick() -> Action {
        if pingInFlight {
            flaggedUnresponsive = true
            return .markUnresponsive
        }
        pingInFlight = true
        return .sendPing
    }

    /// A ping returned. True only when the page was flagged, so the caller
    /// knows the page is responsive again.
    mutating func pong() -> Bool {
        let recovered = flaggedUnresponsive
        pingInFlight = false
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
        pingInFlight = false
        flaggedUnresponsive = false
    }
}
