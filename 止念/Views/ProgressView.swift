import SwiftUI
import SwiftData

struct ProgressView: View {
    @Query(sort: \BreathingSession.date, order: .reverse) private var breathingSessions: [BreathingSession]
    @Query(sort: \JournalEntry.date, order: .reverse) private var journalEntries: [JournalEntry]
    @Query(sort: \AttachmentRecord.date, order: .reverse) private var attachmentRecords: [AttachmentRecord]

    private var streak: Int { calculateStreak() }

    private var totalMinutes: Int {
        breathingSessions.reduce(0) { $0 + $1.durationMinutes }
    }

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Text("练习记录")
                            .font(.system(size: 28, weight: .light, design: .serif))
                            .foregroundColor(Theme.softWhite)
                            .tracking(2)
                        Theme.caption("回顾你的观心之旅")
                    }
                    .padding(.top, 40)

                    HStack(spacing: 16) {
                        StatCard(value: "\(streak)", label: "连续天数", icon: "flame")
                        StatCard(value: "\(totalMinutes)", label: "总分钟数", icon: "clock")
                    }

                    let recentSessions = Array(breathingSessions.prefix(7))
                    if !recentSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "近期呼吸练习", icon: "wind")
                            VStack(spacing: 12) {
                                ForEach(recentSessions) { session in
                                    BreathingSessionRow(session: session)
                                }
                            }
                        }
                        .cardStyle()
                    }

                    let recentJournals = Array(journalEntries.prefix(3))
                    if !recentJournals.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "近期日记", icon: "book.closed")
                            VStack(spacing: 16) {
                                ForEach(recentJournals) { entry in
                                    JournalEntryRow(entry: entry)
                                }
                            }
                        }
                        .cardStyle()
                    }

                    if breathingSessions.isEmpty && journalEntries.isEmpty {
                        EmptyStateView()
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func calculateStreak() -> Int {
        var streak = 0
        var currentDate = Calendar.current.startOfDay(for: Date())

        var practiceDates = Set<Date>()
        for session in breathingSessions {
            practiceDates.insert(Calendar.current.startOfDay(for: session.date))
        }
        for entry in journalEntries {
            practiceDates.insert(Calendar.current.startOfDay(for: entry.date))
        }

        while practiceDates.contains(currentDate) {
            streak += 1
            currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        }
        return streak
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .light))
                .foregroundColor(Theme.gold)
            Text(value)
                .font(.system(size: 36, weight: .ultraLight, design: .serif))
                .foregroundColor(Theme.softWhite)
            Text(label)
                .font(.system(size: 12, weight: .light))
                .foregroundColor(Theme.mutedWhite)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Theme.cardBackground)
        .overlay(Theme.goldBorder)
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(Theme.gold)
            Text(title)
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundColor(Theme.softWhite)
        }
    }
}

struct BreathingSessionRow: View {
    let session: BreathingSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(session.date.formatted(.dateTime.month().day()))
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(Theme.subtleWhite)
                    Text("\(session.durationMinutes)分钟")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(Theme.mutedWhite)
                }
                if !session.feeling.isEmpty {
                    Text(session.feeling)
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(Theme.softWhite)
                        .lineLimit(2)
                }
            }
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(10)
    }
}

struct JournalEntryRow: View {
    let entry: JournalEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(entry.date.formatted(.dateTime.month().day()))
                .font(.system(size: 13, weight: .light))
                .foregroundColor(Theme.subtleWhite)

            if !entry.happiness.isEmpty {
                JournalSnippet(label: "快乐", text: entry.happiness)
            }
            if !entry.anxiety.isEmpty {
                JournalSnippet(label: "焦虑", text: entry.anxiety)
            }
            if !entry.pursuit.isEmpty {
                JournalSnippet(label: "追逐", text: entry.pursuit)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .cornerRadius(10)
    }
}

struct JournalSnippet: View {
    let label: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(Theme.gold.opacity(0.7))
                .frame(width: 36, alignment: .leading)
            Text(text)
                .font(.system(size: 14, weight: .light))
                .foregroundColor(Theme.mutedWhite)
                .lineLimit(1)
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "leaf")
                .font(.system(size: 48, weight: .ultraLight))
                .foregroundColor(Theme.faintWhite)
            Text("开始你的观心之旅")
                .font(.system(size: 16, weight: .light, design: .serif))
                .foregroundColor(Theme.mutedWhite)
            Theme.caption("每一次练习都会记录在这里")
        }
        .padding(.vertical, 60)
    }
}

#Preview {
    NavigationStack { ProgressView() }
        .modelContainer(for: [BreathingSession.self, JournalEntry.self, AttachmentRecord.self], inMemory: true)
}
