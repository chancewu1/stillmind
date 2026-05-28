import SwiftUI
import SwiftData

struct AttachmentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var phase: AttachmentPhase = .input
    @State private var attachment: String = ""
    @State private var canSurvive: Bool? = nil
    @State private var source: String = ""
    @State private var reflection: String = ""

    enum AttachmentPhase {
        case input, survivalQuestion, sourceQuestion, reflection
    }

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Text("执着观察")
                            .font(.system(size: 28, weight: .light, design: .serif))
                            .foregroundColor(Theme.softWhite)
                            .tracking(2)
                        Theme.caption("看清执念的本质")
                    }
                    .padding(.top, 40)

                    Group {
                        switch phase {
                        case .input:
                            AttachmentInputView(attachment: $attachment) {
                                withAnimation(.easeInOut(duration: 0.5)) { phase = .survivalQuestion }
                            }

                        case .survivalQuestion:
                            SurvivalQuestionView(attachment: attachment) { answer in
                                canSurvive = answer
                                withAnimation(.easeInOut(duration: 0.5)) { phase = .sourceQuestion }
                            }

                        case .sourceQuestion:
                            SourceQuestionView { answer in
                                source = answer
                                reflection = AppContent.getReflection(canSurvive: canSurvive ?? true, source: answer)
                                withAnimation(.easeInOut(duration: 0.5)) { phase = .reflection }
                            }

                        case .reflection:
                            ReflectionView(reflection: reflection, onSave: saveRecord, onSkip: { dismiss() })
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .trailing)))

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if phase != .input {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation { goBack() }
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .foregroundColor(Theme.mutedWhite)
                            .font(.system(size: 14))
                    }
                }
            }
        }
    }

    private func goBack() {
        switch phase {
        case .survivalQuestion: phase = .input
        case .sourceQuestion:   phase = .survivalQuestion
        case .reflection:       phase = .sourceQuestion
        default: break
        }
    }

    private func saveRecord() {
        modelContext.insert(AttachmentRecord(
            attachment: attachment,
            canSurvive: canSurvive ?? true,
            source: source,
            reflection: reflection
        ))
        dismiss()
    }
}

// MARK: - Input Phase

struct AttachmentInputView: View {
    @Binding var attachment: String
    let onNext: () -> Void

    private var canProceed: Bool {
        !attachment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 28) {
            VStack(alignment: .leading, spacing: 16) {
                Text("你现在在执着什么？")
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(Theme.gold)

                Theme.body("可以是一个结果、一段关系、一个目标，或者任何让你焦虑的事。")
                    .fixedSize(horizontal: false, vertical: true)
            }

            TextField("写下你的执着...", text: $attachment, axis: .vertical)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(Theme.softWhite)
                .lineLimit(3...10)
                .padding(20)
                .background(Color.white.opacity(0.03))
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.faintWhite, lineWidth: 1))

            Button(action: onNext) {
                HStack(spacing: 8) {
                    Text("继续")
                    Image(systemName: "arrow.right").font(.system(size: 14))
                }
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundColor(canProceed ? Theme.deepGreen : Theme.subtleWhite)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(canProceed ? Theme.gold : Theme.faintWhite)
                .cornerRadius(28)
            }
            .disabled(!canProceed)
            .padding(.top, 8)
        }
        .cardStyle()
    }
}

// MARK: - Survival Question

struct SurvivalQuestionView: View {
    let attachment: String
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                (Text("如果这个东西得不到，").foregroundColor(Theme.softWhite)
                + Text("你还能活吗？").foregroundColor(Theme.gold))
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .multilineTextAlignment(.center)

                Text("\"\(attachment)\"")
                    .font(.system(size: 15, weight: .light, design: .serif))
                    .foregroundColor(Theme.mutedWhite)
                    .italic()
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }

            VStack(spacing: 12) {
                AnswerButton(text: "能，只是会不甘心") { onAnswer(true) }
                AnswerButton(text: "感觉不能") { onAnswer(false) }
            }
        }
        .cardStyle()
    }
}

// MARK: - Source Question

struct SourceQuestionView: View {
    let onAnswer: (String) -> Void

    var body: some View {
        VStack(spacing: 28) {
            Text("这个执着来自什么？")
                .font(.system(size: 18, weight: .regular, design: .serif))
                .foregroundColor(Theme.gold)

            VStack(spacing: 12) {
                ForEach(["恐惧", "欲望", "面子", "其他"], id: \.self) { source in
                    AnswerButton(text: source) { onAnswer(source) }
                }
            }
        }
        .cardStyle()
    }
}

// MARK: - Reflection

struct ReflectionView: View {
    let reflection: String
    let onSave: () -> Void
    let onSkip: () -> Void

    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 32) {
            Text(reflection)
                .font(.system(size: 16, weight: .light, design: .serif))
                .foregroundColor(Theme.softWhite)
                .lineSpacing(10)
                .multilineTextAlignment(.leading)
                .opacity(opacity)

            HStack(spacing: 20) {
                Button(action: onSkip) {
                    Text("不保存")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(Theme.subtleWhite)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().stroke(Theme.faintWhite, lineWidth: 1))
                }

                Button(action: onSave) {
                    Text("保存这次观察")
                        .font(.system(size: 14, weight: .regular, design: .serif))
                        .foregroundColor(Theme.deepGreen)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Theme.gold)
                        .clipShape(Capsule())
                }
            }
            .opacity(opacity)
        }
        .cardStyle()
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) { opacity = 1 }
        }
    }
}

// MARK: - Answer Button

struct AnswerButton: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 15, weight: .light, design: .serif))
                .foregroundColor(Theme.softWhite)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.faintWhite, lineWidth: 1))
        }
    }
}

#Preview {
    NavigationStack { AttachmentView() }
        .modelContainer(for: AttachmentRecord.self, inMemory: true)
}
