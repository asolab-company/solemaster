import Observation
import SwiftUI
import WebKit

@MainActor
@Observable
final class RemoteWebState {
  var isLoading = true
  var failure: WebLoadFailure?

  func retry() {
    failure = nil
    isLoading = true
  }
}

struct RemoteWebView: View {
  let url: URL
  @Environment(\.scenePhase) private var scenePhase
  @State private var state = RemoteWebState()

  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      if let failure = state.failure {
        ContentUnavailableView {
          Label(failure.title, systemImage: failure.systemImage)
        } description: {
          Text(failure.message(host: url.host ?? "The website"))
        } actions: {
          Button("Try again") { state.retry() }
            .accessibilityIdentifier("web.retry")
        }
        .accessibilityIdentifier("web.error")
      } else {
        EmbeddedWebView(url: url, state: state)
      }

    }
    .background(Color.black)
    .onAppear { AppOrientation.setWebMode(true) }
    .onDisappear { AppOrientation.setWebMode(false) }
    .onChange(of: scenePhase) { _, phase in
      if phase == .active { AppOrientation.setWebMode(true) }
    }
  }
}

private struct EmbeddedWebView: UIViewRepresentable {
  let url: URL
  let state: RemoteWebState

  func makeCoordinator() -> Coordinator { Coordinator(state: state) }

  func makeUIView(context: Context) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .default()
    let webView = WKWebView(frame: .zero, configuration: configuration)
    webView.backgroundColor = .black
    webView.scrollView.backgroundColor = .black
    webView.underPageBackgroundColor = .black
    webView.isOpaque = false
    webView.navigationDelegate = context.coordinator
    webView.allowsBackForwardNavigationGestures = true
    webView.isInspectable = false
    webView.accessibilityIdentifier = "web.content"
    context.coordinator.beginLoading(webView)
    webView.load(URLRequest(url: url, timeoutInterval: 15))
    return webView
  }

  func updateUIView(_ webView: WKWebView, context: Context) {}

  static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
    coordinator.watchdog.cancel()
    webView.navigationDelegate = nil
    webView.stopLoading()
  }

  @MainActor
  final class Coordinator: NSObject, WKNavigationDelegate {
    let state: RemoteWebState
    let watchdog = WebLoadWatchdog()

    init(state: RemoteWebState) { self.state = state }

    func beginLoading(_ webView: WKWebView) {
      guard state.failure == nil else { return }
      state.isLoading = true
      watchdog.start { [weak self, weak webView] in
        self?.fail(.timedOut)
        webView?.stopLoading()
      }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
      beginLoading(webView)
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
      finishLoading()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
      finishLoading()
    }

    func webView(
      _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
      withError error: Error
    ) {
      handle(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
      handle(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { fail(.contentProcess) }

    func webView(
      _ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
      decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
      guard let url = navigationAction.request.url,
        url.scheme?.lowercased() == "https" || url.absoluteString == "about:blank"
      else {
        decisionHandler(.cancel)
        if navigationAction.targetFrame?.isMainFrame != false && state.isLoading {
          fail(.unsupportedURL)
        }
        return
      }
      if navigationAction.targetFrame == nil {
        decisionHandler(.cancel)
        webView.load(navigationAction.request)
        return
      }
      decisionHandler(.allow)
    }

    func webView(
      _ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse,
      decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
    ) {
      if navigationResponse.isForMainFrame,
        let response = navigationResponse.response as? HTTPURLResponse,
        response.statusCode >= 400
      {
        decisionHandler(.cancel)
        fail(.httpStatus(response.statusCode))
        return
      }
      decisionHandler(.allow)
    }

    private func handle(_ error: Error) {
      guard let failure = WebLoadFailure.from(error) else { return }
      fail(failure)
    }

    private func finishLoading() {
      guard state.failure == nil else { return }
      watchdog.cancel()
      state.isLoading = false
    }

    private func fail(_ failure: WebLoadFailure) {
      watchdog.cancel()
      state.isLoading = false
      state.failure = failure
    }
  }
}
