import AVFoundation
import Foundation
import UIKit

final class SoundService {
    static let shared = SoundService()

    private var sfxPlayers: [String: [AVAudioPlayer]] = [:]
    private var bgmPlayer: AVAudioPlayer?
    private var isInitialized = false

    private(set) var isMuted: Bool = false
    private(set) var isMusicEnabled: Bool = true
    private(set) var isCatVoiceEnabled: Bool = true
    private(set) var isHapticEnabled: Bool = true

    private init() {}

    func initialize() {
        guard !isInitialized else { return }
        isInitialized = true

        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Ignore audio session configuration errors on headless test environments
        }

        preloadSfx(key: "tap", filename: "sfx_tap")
        preloadSfx(key: "queen", filename: "sfx_queen")
        preloadSfx(key: "meow", filename: "sfx_meow")
        preloadSfx(key: "error", filename: "sfx_error")
        preloadSfx(key: "win", filename: "sfx_win")
        preloadSfx(key: "click", filename: "sfx_click")

        if let bgmUrl = Bundle.main.url(forResource: "bgm_cozy", withExtension: "wav") {
            do {
                let player = try AVAudioPlayer(contentsOf: bgmUrl)
                player.numberOfLoops = -1
                player.volume = 0.45
                player.prepareToPlay()
                bgmPlayer = player
                if isMusicEnabled {
                    player.play()
                }
            } catch {
                // Ignore audio error
            }
        }
    }

    private func preloadSfx(key: String, filename: String) {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "wav") else { return }
        var pool: [AVAudioPlayer] = []
        for _ in 0..<3 {
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                pool.append(player)
            }
        }
        sfxPlayers[key] = pool
    }

    func setMuted(_ muted: Bool) {
        isMuted = muted
    }

    func setMusicEnabled(_ enabled: Bool) {
        isMusicEnabled = enabled
        if enabled {
            startBgm()
        } else {
            pauseBgm()
        }
    }

    func setCatVoiceEnabled(_ enabled: Bool) {
        isCatVoiceEnabled = enabled
    }

    func setHapticEnabled(_ enabled: Bool) {
        isHapticEnabled = enabled
    }

    func startBgm() {
        guard isMusicEnabled else { return }
        if !isInitialized {
            initialize()
        }
        if let player = bgmPlayer, !player.isPlaying {
            player.play()
        }
    }

    func pauseBgm() {
        if let player = bgmPlayer, player.isPlaying {
            player.pause()
        }
    }

    func stopBgm() {
        bgmPlayer?.stop()
        bgmPlayer?.currentTime = 0
    }

    func playTap() { play("tap") }
    func playQueen() { play("queen") }
    func playMeow() {
        if isCatVoiceEnabled { play("meow") }
    }
    func playError() { play("error") }
    func playWin() { play("win") }
    func playClick() { play("click") }

    func heavyHaptic() {
        guard isHapticEnabled else { return }
        DispatchQueue.main.async {
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.prepare()
            generator.impactOccurred()
        }
    }

    private func play(_ key: String) {
        guard !isMuted else { return }
        if !isInitialized { initialize() }
        guard let pool = sfxPlayers[key], !pool.isEmpty else { return }
        if let idle = pool.first(where: { !$0.isPlaying }) {
            idle.currentTime = 0
            idle.play()
        } else if let first = pool.first {
            first.currentTime = 0
            first.play()
        }
    }
}
