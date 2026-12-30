//
//  DeviceGatewayLogging.swift
//  Minimuxer
//
//  Created by Magesh K on 22/08/26.
//  Copyright © 2026 SideStore. All rights reserved.
//

import Foundation

public enum DeviceGatewayLogging {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var _isLoggingEnabled: Bool = true

    public static var isLoggingEnabled: Bool {
        lock.withLock { _isLoggingEnabled }
    }

    public static func setLogging(_ enabled: Bool) {
        lock.withLock { _isLoggingEnabled = enabled }
    }

    // fork: a periodic path (the heartbeat, every MinimuxerConstants.heartbeatInterval)
    // printed the same 5 lines on every cycle, which buried the lines that explain a
    // failure. Lines from such a path go through `repeatDecision` instead: print on the
    // first occurrence and whenever the text changes, otherwise stay silent and emit one
    // summary per `summaryEvery` seconds carrying how many were skipped.
    private struct Repeat {
        var text: String
        var lastLogged: Date
        var skipped: Int
    }
    private nonisolated(unsafe) static var repeats: [String: Repeat] = [:]

    /// Pure state transition, so it can be tested with synthetic dates.
    static func repeatDecision(key: String, message: String, now: Date, summaryEvery: TimeInterval)
        -> (emit: Bool, skipped: Int)
    {
        lock.withLock {
            if let previous = repeats[key], previous.text == message {
                var entry = previous
                entry.skipped += 1
                guard now.timeIntervalSince(entry.lastLogged) >= summaryEvery else {
                    repeats[key] = entry
                    return (false, 0)
                }
                entry.lastLogged = now
                repeats[key] = entry
                return (true, entry.skipped)
            }
            repeats[key] = Repeat(text: message, lastLogged: now, skipped: 0)
            return (true, 0)
        }
    }

    /// `debugLog` for a line a loop prints over and over. See `repeatDecision`.
    public static func throttledDebug(_ text: @autoclosure () -> String, key: String,
                                      summaryEvery: TimeInterval = 600, now: Date = Date()) {
        let message = text()
        let decision = repeatDecision(key: key, message: message, now: now, summaryEvery: summaryEvery)
        guard decision.emit else { return }
        debugLog(decision.skipped > 0 ? "\(message)  [相同日志已重复 \(decision.skipped) 次]" : message)
    }

    /// `verboseLog` for a line a loop prints over and over. See `repeatDecision`.
    public static func throttledVerbose(_ text: @autoclosure () -> String, key: String,
                                        summaryEvery: TimeInterval = 600, now: Date = Date()) {
        guard isLoggingEnabled else { return }
        let message = text()
        let decision = repeatDecision(key: key, message: message, now: now, summaryEvery: summaryEvery)
        guard decision.emit else { return }
        verboseLog(decision.skipped > 0 ? "\(message)  [相同日志已重复 \(decision.skipped) 次]" : message)
    }
}

private func getFastTimestamp() -> String {
    let now = Date()
    let cal = Calendar.current
    let comps = cal.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: now)
    let ms = (comps.nanosecond ?? 0) / 1_000_000
    return String(format: "%04d-%02d-%02dT%02d:%02d:%02d.%03d",
                  comps.year ?? 0, comps.month ?? 0, comps.day ?? 0,
                  comps.hour ?? 0, comps.minute ?? 0, comps.second ?? 0,
                  ms)
}

private func getTag(level: String) -> String {
    let timestamp = getFastTimestamp()
    return "\(timestamp) \(level): "
}

public func debugLog(_ text: @autoclosure () -> String) {
    let message = text()
    if !message.isEmpty && message.allSatisfy({ $0 == "\n" || $0 == "\r" }) {
        print(message, terminator: "")
    } else {
        print("\(getTag(level: "[D]"))\(message)")
    }
}

public func verboseLog(_ text: @autoclosure () -> String) {
    if DeviceGatewayLogging.isLoggingEnabled {
        let message = text()
        if !message.isEmpty && message.allSatisfy({ $0 == "\n" || $0 == "\r" }) {
            print(message, terminator: "")
        } else {
            print("\(getTag(level: "[V]"))\(message)")
        }
    }
}
