import Foundation
import os

// What the phone keeps so the app opens whole with no house in reach: the
// paintings, the line, Home's words, the letters and their pictures, the
// taps not yet heard. All of it in Application Support, which the system
// never empties on its own (Caches it may, under storage pressure, and the
// offline shelf once lived there). What was in Caches is moved over once.
enum Kept {
    static let root: URL = {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    private static let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]

    // A kept file by name; one of that name still in Caches is moved here first.
    static func file(_ name: String) -> URL {
        let url = root.appendingPathComponent(name)
        adopt(name, to: url)
        return url
    }

    // A kept folder by name, made if missing, left out of the phone's backup
    // (the house can always serve it again); one in Caches is moved here first.
    static func folder(_ name: String) -> URL {
        var url = root.appendingPathComponent(name, isDirectory: true)
        adopt(name, to: url)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
        return url
    }

    // A write that says when it fails: what the phone could not keep is in
    // the phone's own log, by the file's name, never dropped in silence.
    private static let log = Logger(subsystem: "Prabhchintan.Chintan", category: "kept")

    @discardableResult
    static func write(_ data: Data, to url: URL) -> Bool {
        do {
            try data.write(to: url, options: .atomic)
            return true
        } catch {
            log.error("could not keep \(url.lastPathComponent, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    private static func adopt(_ name: String, to url: URL) {
        let old = caches.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: old.path) else { return }
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: old)
        } else {
            try? FileManager.default.moveItem(at: old, to: url)
        }
    }
}
