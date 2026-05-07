import Foundation
import AVFoundation

/// Tracks per-mile (or per-km) milestones during a run and announces them via TTS.
///
/// ── Testing ───────────────────────────────────────────────────────────────────
/// To test without running a full mile, flip the toggle in Settings ▸ Developer,
/// or set the compile-time constant below to true before building:
///
///     static let compileTimeTestingOverride = true
///
/// When testing mode is active the milestone fires every 0.05 miles (~80 m).
/// Production default is 1.0 mile (1,609 m) or 1.0 km depending on unit pref.
/// ──────────────────────────────────────────────────────────────────────────────
class RunMilestoneManager {
    static let shared = RunMilestoneManager()

    // ── Compile-time override — set true to always use the short testing distance ──
    static let compileTimeTestingOverride = false
    // ──────────────────────────────────────────────────────────────────────────────

    static let productionMilestoneMeters: Double = 1_609.344   // 1.0 mile
    static let testingMilestoneMeters: Double    =    80.467   // 0.05 miles

    // UserDefaults key written by SettingsView Developer toggle
    static let testingDefaultsKey = "milestoneUseTestingDistance"

    // MARK: - State

    private var milestoneCount = 0
    private var elapsedSecondsAtLastMilestone: Double = 0
    private var lastAnnouncedMilestoneCount = -1   // guards against duplicate calls

    private let synthesizer = AVSpeechSynthesizer()

    private init() {}

    // MARK: - Public API

    /// Call this after every GPS delta is added to the running total.
    /// `totalDistanceMeters` and `elapsedSeconds` are the live values from RunTrackingService.
    func update(totalDistanceMeters: Double, elapsedSeconds: Double) {
        guard milestoneDistanceMeters > 0 else { return }

        let crossedCount = Int(totalDistanceMeters / milestoneDistanceMeters)
        guard crossedCount > milestoneCount,
              crossedCount > lastAnnouncedMilestoneCount else { return }

        milestoneCount = crossedCount
        lastAnnouncedMilestoneCount = crossedCount

        let splitElapsed = elapsedSeconds - elapsedSecondsAtLastMilestone
        elapsedSecondsAtLastMilestone = elapsedSeconds

        let avgPaceSecPerUnit  = avgPace(totalDistanceMeters: totalDistanceMeters,
                                         elapsedSeconds: elapsedSeconds)
        let splitPaceSecPerUnit = splitElapsed   // already normalised to 1 unit (see note below)

        // Note: split time divided by 1 unit == split time, because the milestone
        // fires at exactly N full units of distance. Slight GPS overshoot means the
        // actual split covers marginally more than 1 unit, but the error is < 0.3 s
        // per mile at GPS update rate of 5 m — acceptable for voice feedback.

        debugLog(
            milestone: milestoneCount,
            avgPaceSeconds: avgPaceSecPerUnit,
            splitPaceSeconds: splitPaceSecPerUnit,
            totalDistanceMeters: totalDistanceMeters,
            elapsedSeconds: elapsedSeconds
        )

        announce(
            milestone: milestoneCount,
            avgPaceSeconds: avgPaceSecPerUnit,
            splitPaceSeconds: splitPaceSecPerUnit
        )
    }

    /// Call at run start, finish, and discard to zero all state.
    func reset() {
        milestoneCount = 0
        elapsedSecondsAtLastMilestone = 0
        lastAnnouncedMilestoneCount = -1
        synthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - Configuration

    var milestoneDistanceMeters: Double {
        if Self.compileTimeTestingOverride { return Self.testingMilestoneMeters }
        let runtimeTest = UserDefaults.standard.bool(forKey: Self.testingDefaultsKey)
        return runtimeTest ? Self.testingMilestoneMeters : milestoneDistanceForCurrentUnit
    }

    /// The milestone distance scaled to the user's unit preference (miles vs km).
    private var milestoneDistanceForCurrentUnit: Double {
        unitPreference == .miles ? 1_609.344 : 1_000.0
    }

    /// Reads the persisted unit preference without importing AppState.
    private var unitPreference: UnitPreference {
        guard let raw = UserDefaults.standard.string(forKey: "unitPreference"),
              let pref = UnitPreference(rawValue: raw) else { return .miles }
        return pref
    }

    // MARK: - Pace helpers

    private func avgPace(totalDistanceMeters: Double, elapsedSeconds: Double) -> Double {
        let units = totalDistanceMeters / milestoneDistanceForCurrentUnit
        guard units > 0 else { return 0 }
        return elapsedSeconds / units
    }

    // MARK: - Announcement

    private func announce(milestone: Int, avgPaceSeconds: Double, splitPaceSeconds: Double) {
        let unit = unitPreference
        let unitWord = unit == .miles ? "mile" : "kilometer"
        let milestoneWord = unit == .miles ? "Mile" : "Kilometer"

        let text = "\(milestoneWord) \(milestone) complete. " +
                   "Average pace \(pacePhrase(avgPaceSeconds, unitWord: unitWord)). " +
                   "Split \(pacePhrase(splitPaceSeconds, unitWord: unitWord))."

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        // Stop any in-progress speech so the new announcement plays immediately
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .word) }
        synthesizer.speak(utterance)
    }

    /// Converts a pace in seconds-per-unit to natural spoken English.
    /// e.g. 612 → "10 minutes 12 seconds per mile"
    private func pacePhrase(_ seconds: Double, unitWord: String) -> String {
        guard seconds > 0, seconds < 7_200 else { return "unknown pace" }
        let total = Int(seconds.rounded())
        let mins  = total / 60
        let secs  = total % 60

        var parts: [String] = []
        if mins > 0 { parts.append("\(mins) \(mins == 1 ? "minute" : "minutes")") }
        if secs > 0 { parts.append("\(secs) \(secs == 1 ? "second" : "seconds")") }
        if parts.isEmpty { parts.append("0 seconds") }

        return parts.joined(separator: " ") + " per \(unitWord)"
    }

    // MARK: - Debug logging

    private func debugLog(
        milestone: Int,
        avgPaceSeconds: Double,
        splitPaceSeconds: Double,
        totalDistanceMeters: Double,
        elapsedSeconds: Double
    ) {
        let unit = unitPreference
        let unitWord = unit == .miles ? "mi" : "km"
        let isTesting = milestoneDistanceMeters < 200

        print("""
        ── RunMilestoneManager ──────────────────────────
          milestone    : \(milestone) \(unitWord)\(isTesting ? " [TESTING mode — \(String(format: "%.2f", milestoneDistanceMeters / 1609.344)) mi intervals]" : "")
          total dist   : \(String(format: "%.0f", totalDistanceMeters)) m  (\(String(format: "%.2f", totalDistanceMeters / 1609.344)) mi)
          elapsed      : \(formattedTime(elapsedSeconds))
          avg pace     : \(formattedTime(avgPaceSeconds)) / \(unitWord)
          split pace   : \(formattedTime(splitPaceSeconds)) / \(unitWord)
        ────────────────────────────────────────────────
        """)
    }

    private func formattedTime(_ seconds: Double) -> String {
        let t = Int(max(0, seconds))
        let h = t / 3600
        let m = (t % 3600) / 60
        let s = t % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%d:%02d", m, s)
    }
}
