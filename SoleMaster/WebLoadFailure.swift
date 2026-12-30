import Foundation

enum WebLoadFailure: Equatable {
  case certificate
  case secureConnection
  case timedOut
  case offline
  case connection
  case httpStatus(Int)
  case unsupportedURL
  case contentProcess
  case unknown

  static func from(_ error: Error) -> Self? {
    let error = error as NSError
    guard error.domain == NSURLErrorDomain else { return .unknown }
    switch URLError.Code(rawValue: error.code) {
    case .cancelled: return nil
    case .serverCertificateHasBadDate, .serverCertificateUntrusted,
      .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid:
      return .certificate
    case .secureConnectionFailed: return .secureConnection
    case .timedOut: return .timedOut
    case .notConnectedToInternet: return .offline
    case .cannotFindHost, .cannotConnectToHost, .networkConnectionLost, .dnsLookupFailed:
      return .connection
    default: return .unknown
    }
  }

  var title: String {
    switch self {
    case .certificate: "Website certificate error"
    case .secureConnection: "Secure connection failed"
    case .timedOut: "Page loading timed out"
    case .offline: "No internet connection"
    case .connection: "Could not connect to website"
    case .httpStatus, .unsupportedURL, .contentProcess, .unknown: "Page unavailable"
    }
  }

  func message(host: String) -> String {
    switch self {
    case .certificate:
      "\(host) presented an invalid HTTPS certificate. The page cannot be opened securely. The website owner needs to fix its certificate."
    case .secureConnection:
      "A secure HTTPS connection to \(host) could not be established."
    case .timedOut:
      "\(host) did not become available within 15 seconds. Try again when the connection and device are responsive."
    case .offline:
      "Connect to the internet and try again."
    case .connection:
      "The connection to \(host) failed. Check the address and your internet connection."
    case .httpStatus(let status):
      "\(host) returned HTTP \(status). Try again later."
    case .unsupportedURL:
      "This page requested an address that cannot be opened securely."
    case .contentProcess:
      "The web page stopped responding. Try loading it again."
    case .unknown:
      "The page could not be loaded. Check your connection and try again."
    }
  }

  var systemImage: String {
    switch self {
    case .certificate, .secureConnection: "lock.trianglebadge.exclamationmark"
    case .timedOut: "clock.badge.exclamationmark"
    default: "wifi.exclamationmark"
    }
  }
}
