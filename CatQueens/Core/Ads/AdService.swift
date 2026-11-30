import Foundation

enum RewardedAdType {
    case revive
    case extraBoosters
}

protocol AdService {
    var isAdAvailable: Bool { get }
    func showRewardedAd(type: RewardedAdType, onRewardEarned: (() -> Void)?) async -> Bool
}

final class MockAdService: AdService {
    let simulatedDurationNanoseconds: UInt64
    let alwaysSucceed: Bool

    init(
        simulatedDurationNanoseconds: UInt64 = 600_000_000,
        alwaysSucceed: Bool = true
    ) {
        self.simulatedDurationNanoseconds = simulatedDurationNanoseconds
        self.alwaysSucceed = alwaysSucceed
    }

    var isAdAvailable: Bool { true }

    func showRewardedAd(
        type: RewardedAdType,
        onRewardEarned: (() -> Void)? = nil
    ) async -> Bool {
        if simulatedDurationNanoseconds > 0 {
            try? await Task.sleep(nanoseconds: simulatedDurationNanoseconds)
        }
        if alwaysSucceed {
            onRewardEarned?()
            return true
        }
        return false
    }
}
