@MainActor
func waitUntil(_ condition: @MainActor () -> Bool) async throws {
    let interval = Duration.milliseconds(10)
    let deadline = ContinuousClock.now + .seconds(5)
    while !condition() {
        if ContinuousClock.now > deadline {
            throw HiddenPanelError.timedOut
        }
        try await Task.sleep(for: interval)
    }
}
