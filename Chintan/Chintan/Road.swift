import Foundation

// The road: where the letter is read while the house is out of reach, as the
// house names it (GET /v1/feed/away: two https doors and the phone's own
// key, kept in the Keychain alone). The feed once asked for it on every
// read; now Home asks once a day, after the house has answered, and a
// Home launch on any later hour of that day asks /v1/home and nothing else.
enum Road {
    private static let askedKey = "road.asked"

    static func freshen(_ house: HouseClient) async {
        let day = Int(Date.now.timeIntervalSince1970 / 86400)
        // Once a day whatever the house answered: a house with no road yet,
        // or a phone that could not keep it, is not asked at every launch.
        guard UserDefaults.standard.integer(forKey: askedKey) != day else { return }
        UserDefaults.standard.set(day, forKey: askedKey)
        guard let road = await house.away() else { return }
        if road != Keychain.loadRoad() { Keychain.saveRoad(road) }
    }

    // The letter's own door on the road, beside the one the house named.
    static func letter() async -> Data? {
        guard let road = Keychain.loadRoad(),
              let url = URL(string: road.url.replacingOccurrences(of: "/chintan/timeline", with: "/chintan/letter")),
              url.scheme == "https" else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        request.setValue("Bearer " + road.token, forHTTPHeaderField: "Authorization")
        guard let (body, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return body
    }
}
