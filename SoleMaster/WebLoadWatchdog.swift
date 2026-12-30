import Foundation

@MainActor
final class WebLoadWatchdog {
  private var task: Task<Void, Never>?

  func start(timeout: Duration = .seconds(15), onTimeout: @escaping @MainActor () -> Void) {
    guard task == nil else { return }
    let deadline = ContinuousClock.now.advanced(by: timeout)
    task = Task { @MainActor [weak self] in
      do {
        try await Task.sleep(until: deadline, clock: .continuous)
      } catch {
        return
      }
      guard !Task.isCancelled, let self else { return }
      self.task = nil
      onTimeout()
    }
  }

  func cancel() {
    task?.cancel()
    task = nil
  }
}
