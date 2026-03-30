import AVFoundation
import AudioToolbox
import SwiftUI
import UIKit

final class GameFeedbackManager: ObservableObject {
    @AppStorage("sound_enabled") var isSoundEnabled: Bool = true
    @AppStorage("vibration_enabled") var isVibrationEnabled: Bool = true

    private var themePlayer: AVAudioPlayer?
    private var effectPlayers: [String: AVAudioPlayer] = [:]

    func playThemeIfNeeded() {
        guard isSoundEnabled else {
            stopTheme()
            return
        }
        playLoopedSound(named: "theme", playerRef: &themePlayer)
    }

    func stopTheme() {
        themePlayer?.stop()
        themePlayer?.currentTime = 0
    }

    func playButton() {
        playEffect(named: "button")
    }

    func playError() {
        playEffect(named: "error")
    }

    func playWin() {
        playEffect(named: "win")
    }

    func vibrateErrorIfNeeded() {
        guard isVibrationEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }

    private func playEffect(named name: String) {
        guard isSoundEnabled else { return }
        if effectPlayers[name] == nil {
            effectPlayers[name] = makePlayer(named: name)
        }
        guard let player = effectPlayers[name] else { return }
        player.currentTime = 0
        player.play()
    }

    private func playLoopedSound(named name: String, playerRef: inout AVAudioPlayer?) {
        if playerRef == nil {
            playerRef = makePlayer(named: name)
            playerRef?.numberOfLoops = -1
        }
        guard let player = playerRef, !player.isPlaying else { return }
        player.currentTime = 0
        player.play()
    }

    private func makePlayer(named name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else { return nil }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            return player
        } catch {
            return nil
        }
    }
}

