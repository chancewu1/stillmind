import SwiftUI
import SwiftData
import AudioToolbox
import AVFoundation

struct BreathingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var phase: BreathingPhase = .selection
    @State private var selectedDuration: Int = 10
    @State private var preparationQuote: String = ""

    enum BreathingPhase {
        case selection, preparation, breathing, result
    }

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            switch phase {
            case .selection:
                DurationSelectionView(selectedDuration: $selectedDuration) {
                    preparationQuote = AppContent.randomPreparationQuote()
                    withAnimation(.easeInOut(duration: 1.0)) { phase = .preparation }
                }
                .transition(.opacity)

            case .preparation:
                PreparationView(quote: preparationQuote) {
                    withAnimation(.easeInOut(duration: 1.0)) { phase = .breathing }
                }
                .transition(.opacity)

            case .breathing:
                BreathingTimerView(totalMinutes: selectedDuration) {
                    AudioServicesPlaySystemSound(1013)
                    withAnimation(.easeInOut(duration: 1.0)) { phase = .result }
                }
                .transition(.opacity)

            case .result:
                BreathingResultView(durationMinutes: selectedDuration) { feeling in
                    modelContext.insert(BreathingSession(durationMinutes: selectedDuration, feeling: feeling))
                    dismiss()
                } onSkip: {
                    modelContext.insert(BreathingSession(durationMinutes: selectedDuration, feeling: ""))
                    dismiss()
                }
                .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(phase != .selection)
        .toolbar {
            if phase == .preparation || phase == .breathing {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        withAnimation { phase = .selection }
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.mutedWhite)
                    }
                }
            }
        }
    }
}

// MARK: - Duration Selection

struct DurationSelectionView: View {
    @Binding var selectedDuration: Int
    let onConfirm: () -> Void

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            VStack(spacing: 16) {
                Text("选择时长")
                    .font(.system(size: 24, weight: .light, design: .serif))
                    .foregroundColor(Theme.softWhite)
                    .tracking(2)
                Theme.caption("专注于呼吸，回到当下")
            }

            HStack(spacing: 20) {
                ForEach([5, 10, 15], id: \.self) { duration in
                    Button { selectedDuration = duration } label: {
                        VStack(spacing: 8) {
                            Text("\(duration)")
                                .font(.system(size: 32, weight: .light, design: .serif))
                                .foregroundColor(selectedDuration == duration ? Theme.gold : Theme.softWhite)
                            Text("分钟")
                                .font(.system(size: 12, weight: .light))
                                .foregroundColor(selectedDuration == duration ? Theme.gold : Theme.mutedWhite)
                        }
                        .frame(width: 80, height: 80)
                        .background(
                            Circle().stroke(selectedDuration == duration ? Theme.gold : Theme.faintWhite, lineWidth: 1)
                        )
                    }
                }
            }

            Button(action: onConfirm) {
                Text("开始")
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(Theme.deepGreen)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 16)
                    .background(Theme.gold)
                    .cornerRadius(30)
            }
            .padding(.top, 20)

            Spacer()
        }
        .padding(24)
    }
}

// MARK: - Preparation

struct PreparationView: View {
    let quote: String
    let onReady: () -> Void

    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 60) {
            Spacer()

            Theme.quote("\"\(quote)\"")
                .padding(.horizontal, 40)
                .opacity(opacity)

            Button(action: onReady) {
                Text("我准备好了")
                    .font(.system(size: 16, weight: .light, design: .serif))
                    .foregroundColor(Theme.softWhite)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Capsule().stroke(Theme.gold.opacity(0.5), lineWidth: 1))
            }
            .opacity(opacity)

            Spacer()
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.5)) { opacity = 1 }
        }
    }
}

// MARK: - Breathing Timer

struct BreathingTimerView: View {
    let totalMinutes: Int
    let onComplete: () -> Void

    @State private var elapsedSeconds: Int = 0
    @State private var breathPhase: BreathPhase = .inhale
    @State private var circleScale: CGFloat = 0.6
    @State private var timer: Timer?
    @State private var audioPlayer: AVAudioPlayer?

    enum BreathPhase: String {
        case inhale = "吸气"
        case hold = "屏息"
        case exhale = "呼气"
    }

    private let inhaleDuration: Double = 4
    private let holdDuration: Double = 2
    private let exhaleDuration: Double = 6

    private var cycleDuration: Double { inhaleDuration + holdDuration + exhaleDuration }
    private var totalSeconds: Int { totalMinutes * 60 }

    private var remainingTime: String {
        let remaining = max(0, totalSeconds - elapsedSeconds)
        return String(format: "%d:%02d", remaining / 60, remaining % 60)
    }

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Theme.gold.opacity(0.08))
                    .frame(width: 200, height: 200)
                    .scaleEffect(circleScale)

                Circle()
                    .stroke(Theme.gold.opacity(0.4), lineWidth: 1.5)
                    .frame(width: 200, height: 200)
                    .scaleEffect(circleScale)

                Text(breathPhase.rawValue)
                    .font(.system(size: 20, weight: .light, design: .serif))
                    .foregroundColor(Theme.gold)
            }

            Text(remainingTime)
                .font(.system(size: 48, weight: .ultraLight, design: .monospaced))
                .foregroundColor(Theme.softWhite)

            Spacer()
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            startAmbientSound()
            startBreathing()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            timer?.invalidate()
            audioPlayer?.stop()
        }
    }

    private func startAmbientSound() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        guard let url = Bundle.main.url(forResource: "15312", withExtension: "wav") else { return }
        audioPlayer = try? AVAudioPlayer(contentsOf: url)
        audioPlayer?.numberOfLoops = -1  // 无限循环
        audioPlayer?.volume = 0.6
        audioPlayer?.play()
    }

    private func startBreathing() {
        animateCycle()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            elapsedSeconds += 1
            if elapsedSeconds >= totalSeconds {
                timer?.invalidate()
                audioPlayer?.stop()
                onComplete()
            }
        }
    }

    private func animateCycle() {
        breathPhase = .inhale
        withAnimation(.easeInOut(duration: inhaleDuration)) { circleScale = 1.0 }

        DispatchQueue.main.asyncAfter(deadline: .now() + inhaleDuration) {
            guard elapsedSeconds < totalSeconds else { return }
            breathPhase = .hold
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + inhaleDuration + holdDuration) {
            guard elapsedSeconds < totalSeconds else { return }
            breathPhase = .exhale
            withAnimation(.easeInOut(duration: exhaleDuration)) { circleScale = 0.6 }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + cycleDuration) {
            guard elapsedSeconds < totalSeconds else { return }
            animateCycle()
        }
    }
}

// MARK: - Result

struct BreathingResultView: View {
    let durationMinutes: Int
    let onSave: (String) -> Void
    let onSkip: () -> Void

    @State private var feeling: String = ""
    @State private var wisdomQuote: String = ""
    @State private var showInput: Bool = false

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            Theme.quote("\"\(wisdomQuote)\"")
                .padding(.horizontal, 40)

            if showInput {
                VStack(spacing: 20) {
                    Text("此刻，你有什么感受？")
                        .font(.system(size: 16, weight: .light, design: .serif))
                        .foregroundColor(Theme.mutedWhite)

                    TextField("", text: $feeling, axis: .vertical)
                        .font(.system(size: 16, weight: .light))
                        .foregroundColor(Theme.softWhite)
                        .padding(16)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.faintWhite, lineWidth: 1))
                        .lineLimit(3...6)

                    HStack(spacing: 20) {
                        Button(action: onSkip) {
                            Text("跳过")
                                .font(.system(size: 14, weight: .light))
                                .foregroundColor(Theme.subtleWhite)
                        }

                        Button { onSave(feeling) } label: {
                            Text("记录")
                                .font(.system(size: 16, weight: .regular, design: .serif))
                                .foregroundColor(Theme.deepGreen)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(Theme.gold)
                                .cornerRadius(24)
                        }
                    }
                }
                .padding(.horizontal, 32)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            Spacer()
        }
        .onAppear {
            wisdomQuote = AppContent.randomWisdomQuote()
            withAnimation(.easeIn(duration: 1.5).delay(1.0)) { showInput = true }
        }
    }
}

#Preview {
    NavigationStack {
        BreathingView()
    }
    .modelContainer(for: BreathingSession.self, inMemory: true)
}
