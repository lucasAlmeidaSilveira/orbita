import Foundation

/// Wire format of the usage endpoint. The endpoint is undocumented, so every
/// field is optional and unknown fields are ignored: a change on the server
/// should degrade one row, not break the whole app.
struct UsageResponse: Decodable {
    struct Limit: Decodable {
        struct Scope: Decodable {
            struct Model: Decodable {
                let displayName: String?
            }
            let model: Model?
        }

        let kind: String
        let percent: Double?
        let resetsAt: String?
        let scope: Scope?
    }

    /// Older shape: one fixed key per window.
    struct Window: Decodable {
        let utilization: Double?
        let resetsAt: String?
    }

    let limits: LossyArray<Limit>?
    let fiveHour: Window?
    let sevenDay: Window?
    let sevenDayOpus: Window?
    let sevenDaySonnet: Window?

    static func decode(_ data: Data) throws -> UsageResponse {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(UsageResponse.self, from: data)
    }
}

extension UsageSnapshot {
    init(response: UsageResponse, plan: String?, fetchedAt: Date) {
        var limits = (response.limits?.elements ?? []).map(UsageLimit.init(wire:))
        if limits.isEmpty {
            limits = Self.legacyLimits(from: response)
        }
        self.init(limits: Self.normalized(limits), plan: plan, fetchedAt: fetchedAt)
    }

    private static func legacyLimits(from response: UsageResponse) -> [UsageLimit] {
        let windows: [(UsageLimit.Kind, UsageResponse.Window?)] = [
            (.session, response.fiveHour),
            (.weekly, response.sevenDay),
            (.weeklyModel("Opus"), response.sevenDayOpus),
            (.weeklyModel("Sonnet"), response.sevenDaySonnet),
        ]
        return windows.compactMap { kind, window in
            guard let window, let utilization = window.utilization else { return nil }
            return UsageLimit(
                id: kind.stableID,
                kind: kind,
                usedPercent: utilization,
                resetsAt: window.resetsAt.flatMap(ISO8601Timestamp.parse)
            )
        }
    }

    /// Stable display order (session, weekly, per-model, unknown) and unique ids.
    private static func normalized(_ limits: [UsageLimit]) -> [UsageLimit] {
        var seen: [String: Int] = [:]
        let unique = limits.map { limit -> UsageLimit in
            let count = seen[limit.id, default: 0]
            seen[limit.id] = count + 1
            guard count > 0 else { return limit }
            return UsageLimit(
                id: "\(limit.id)#\(count)",
                kind: limit.kind,
                usedPercent: limit.usedPercent,
                resetsAt: limit.resetsAt
            )
        }
        return unique.enumerated()
            .sorted { ($0.element.kind.rank, $0.offset) < ($1.element.kind.rank, $1.offset) }
            .map(\.element)
    }
}

private extension UsageLimit {
    init(wire: UsageResponse.Limit) {
        let kind: Kind
        switch (wire.kind, wire.scope?.model?.displayName) {
        case ("session", _): kind = .session
        case ("weekly_all", _): kind = .weekly
        case ("weekly_scoped", let model?) where !model.isEmpty: kind = .weeklyModel(model)
        default: kind = .other(wire.kind)
        }
        self.init(
            id: kind.stableID,
            kind: kind,
            usedPercent: wire.percent ?? 0,
            resetsAt: wire.resetsAt.flatMap(ISO8601Timestamp.parse)
        )
    }
}

private extension UsageLimit.Kind {
    var stableID: String {
        switch self {
        case .session: "session"
        case .weekly: "weekly"
        case .weeklyModel(let model): "weekly:\(model.lowercased())"
        case .other(let name): "other:\(name)"
        }
    }

    var rank: Int {
        switch self {
        case .session: 0
        case .weekly: 1
        case .weeklyModel: 2
        case .other: 3
        }
    }
}
