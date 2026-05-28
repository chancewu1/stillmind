import SwiftUI
import SwiftData

struct JournalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]

    @State private var happiness: String = ""
    @State private var anxiety: String = ""
    @State private var pursuit: String = ""
    @State private var showSaved: Bool = false

    private var todayEntry: JournalEntry? {
        entries.first { $0.isToday }
    }

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Text("每日三问")
                            .font(.system(size: 28, weight: .light, design: .serif))
                            .foregroundColor(Theme.softWhite)
                            .tracking(2)
                        Theme.caption("觉察此刻的内心")
                    }
                    .padding(.top, 40)

                    if let entry = todayEntry {
                        CompletedJournalView(entry: entry)
                    } else {
                        JournalInputForm(
                            happiness: $happiness,
                            anxiety: $anxiety,
                            pursuit: $pursuit,
                            onSave: saveEntry
                        )
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }

            if showSaved {
                SavedConfirmationOverlay()
                    .transition(.opacity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func saveEntry() {
        guard !happiness.isEmpty || !anxiety.isEmpty || !pursuit.isEmpty else { return }
        modelContext.insert(JournalEntry(happiness: happiness, anxiety: anxiety, pursuit: pursuit))
        withAnimation { showSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
    }
}

// MARK: - Input Form

struct JournalInputForm: View {
    @Binding var happiness: String
    @Binding var anxiety: String
    @Binding var pursuit: String
    let onSave: () -> Void

    private var canSave: Bool {
        !happiness.isEmpty || !anxiety.isEmpty || !pursuit.isEmpty
    }

    var body: some View {
        VStack(spacing: 28) {
            JournalQuestionCard(question: AppContent.journalQuestions[0], answer: $happiness, placeholder: "小事也算...")
            JournalQuestionCard(question: AppContent.journalQuestions[1], answer: $anxiety, placeholder: "那一刻你在想什么...")
            JournalQuestionCard(question: AppContent.journalQuestions[2], answer: $pursuit, placeholder: "什么在牵引着你...")

            Button(action: onSave) {
                Text("记录今日")
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    .foregroundColor(canSave ? Theme.deepGreen : Theme.subtleWhite)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(canSave ? Theme.gold : Theme.faintWhite)
                    .cornerRadius(28)
            }
            .disabled(!canSave)
            .padding(.top, 12)
        }
    }
}

struct JournalQuestionCard: View {
    let question: String
    @Binding var answer: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(question)
                .font(.system(size: 17, weight: .regular, design: .serif))
                .foregroundColor(Theme.gold)
                .lineSpacing(4)

            TextField(placeholder, text: $answer, axis: .vertical)
                .font(.system(size: 15, weight: .light))
                .foregroundColor(Theme.softWhite)
                .lineLimit(3...8)
                .padding(16)
                .background(Color.white.opacity(0.03))
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.faintWhite, lineWidth: 1))
        }
        .cardStyle()
    }
}

// MARK: - Completed View

struct CompletedJournalView: View {
    let entry: JournalEntry

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.gold)
                Text("今日已记录")
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Theme.mutedWhite)
            }
            .padding(.bottom, 8)

            if !entry.happiness.isEmpty {
                CompletedQuestionCard(question: AppContent.journalQuestions[0], answer: entry.happiness)
            }
            if !entry.anxiety.isEmpty {
                CompletedQuestionCard(question: AppContent.journalQuestions[1], answer: entry.anxiety)
            }
            if !entry.pursuit.isEmpty {
                CompletedQuestionCard(question: AppContent.journalQuestions[2], answer: entry.pursuit)
            }

            Theme.caption("明日可再次记录").padding(.top, 12)
        }
    }
}

struct CompletedQuestionCard: View {
    let question: String
    let answer: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question)
                .font(.system(size: 15, weight: .regular, design: .serif))
                .foregroundColor(Theme.gold.opacity(0.8))
            Text(answer)
                .font(.system(size: 15, weight: .light))
                .foregroundColor(Theme.mutedWhite)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// MARK: - Saved Overlay

struct SavedConfirmationOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 48, weight: .ultraLight))
                    .foregroundColor(Theme.gold)
                Text("已记录")
                    .font(.system(size: 18, weight: .light, design: .serif))
                    .foregroundColor(Theme.softWhite)
            }
        }
    }
}

#Preview {
    NavigationStack { JournalView() }
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
