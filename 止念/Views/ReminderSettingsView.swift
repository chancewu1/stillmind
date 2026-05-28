import SwiftUI

struct ReminderSettingsView: View {
    @StateObject private var manager = NotificationManager.shared
    @State private var showTimePicker = false
    @State private var selectedHour = 9
    @State private var selectedMinute = 0
    @State private var showPermissionAlert = false

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Text("正念提醒")
                            .font(.system(size: 28, weight: .light, design: .serif))
                            .foregroundColor(Theme.softWhite)
                            .tracking(2)

                        Theme.caption("在你选择的时间，轻轻提醒你回到当下")
                    }
                    .padding(.top, 40)

                    if !manager.isAuthorized {
                        PermissionCard {
                            Task {
                                let granted = await manager.requestPermission()
                                if !granted { showPermissionAlert = true }
                            }
                        }
                    }

                    // 提醒列表
                    VStack(spacing: 12) {
                        ForEach(manager.reminders) { reminder in
                            ReminderRow(reminder: reminder) {
                                manager.toggleReminder(id: reminder.id)
                            } onDelete: {
                                if let index = manager.reminders.firstIndex(where: { $0.id == reminder.id }) {
                                    manager.removeReminder(at: IndexSet([index]))
                                }
                            }
                        }
                    }

                    // 添加按钮
                    if manager.reminders.count < 8 {
                        Button {
                            showTimePicker = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 18, weight: .light))
                                Text("添加提醒时间")
                                    .font(.system(size: 16, weight: .light, design: .serif))
                            }
                            .foregroundColor(Theme.gold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
                            )
                        }
                    }

                    // 提醒文案预览
                    VStack(alignment: .leading, spacing: 16) {
                        Theme.caption("提醒内容示例")
                            .padding(.leading, 4)

                        VStack(alignment: .leading, spacing: 10) {
                            ForEach([
                                "我知道你很忙，但5分钟呼吸练习能帮大脑重新清醒。",
                                "停下来一会儿。你的大脑需要喘息的空间。",
                                "五分钟的止念，比一小时的焦虑更有效。"
                            ], id: \.self) { msg in
                                HStack(alignment: .top, spacing: 10) {
                                    Circle()
                                        .fill(Theme.gold.opacity(0.4))
                                        .frame(width: 4, height: 4)
                                        .padding(.top, 7)
                                    Text(msg)
                                        .font(.system(size: 13, weight: .light))
                                        .foregroundColor(Theme.mutedWhite)
                                        .lineSpacing(4)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(12)
                    }

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showTimePicker) {
            TimePickerSheet(hour: $selectedHour, minute: $selectedMinute) {
                manager.addReminder(hour: selectedHour, minute: selectedMinute)
                showTimePicker = false
            } onCancel: {
                showTimePicker = false
            }
        }
        .alert("需要通知权限", isPresented: $showPermissionAlert) {
            Button("去设置") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("请在系统设置中开启「止念•观心」的通知权限。")
        }
        .onAppear {
            manager.checkAuthorizationStatus()
        }
    }
}

// MARK: - Permission Card

struct PermissionCard: View {
    let onEnable: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.slash")
                .font(.system(size: 32, weight: .ultraLight))
                .foregroundColor(Theme.gold.opacity(0.6))

            Text("通知权限未开启")
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundColor(Theme.softWhite)

            Theme.caption("开启后，才能在设定时间收到提醒")

            Button(action: onEnable) {
                Text("开启通知")
                    .font(.system(size: 15, weight: .regular, design: .serif))
                    .foregroundColor(Theme.deepGreen)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Theme.gold)
                    .cornerRadius(24)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.gold.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Reminder Row

struct ReminderRow: View {
    let reminder: ReminderTime
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text(reminder.displayString)
                .font(.system(size: 28, weight: .ultraLight, design: .monospaced))
                .foregroundColor(reminder.isEnabled ? Theme.softWhite : Theme.subtleWhite)
                .frame(width: 90, alignment: .leading)

            Spacer()

            Toggle("", isOn: Binding(
                get: { reminder.isEnabled },
                set: { _ in onToggle() }
            ))
            .tint(Theme.gold)
            .labelsHidden()

            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.faintWhite)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(reminder.isEnabled ? 0.05 : 0.02))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(reminder.isEnabled ? Theme.gold.opacity(0.25) : Theme.faintWhite.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Time Picker Sheet

struct TimePickerSheet: View {
    @Binding var hour: Int
    @Binding var minute: Int
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Theme.backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Text("选择提醒时间")
                    .font(.system(size: 22, weight: .light, design: .serif))
                    .foregroundColor(Theme.softWhite)
                    .tracking(2)
                    .padding(.top, 32)

                HStack(spacing: 0) {
                    Picker("小时", selection: $hour) {
                        ForEach(0..<24, id: \.self) { h in
                            Text(String(format: "%02d", h))
                                .font(.system(size: 32, weight: .ultraLight, design: .monospaced))
                                .foregroundColor(Theme.softWhite)
                                .tag(h)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()

                    Text(":")
                        .font(.system(size: 32, weight: .ultraLight))
                        .foregroundColor(Theme.gold)
                        .frame(width: 20)

                    Picker("分钟", selection: $minute) {
                        ForEach([0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55], id: \.self) { m in
                            Text(String(format: "%02d", m))
                                .font(.system(size: 32, weight: .ultraLight, design: .monospaced))
                                .foregroundColor(Theme.softWhite)
                                .tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()
                }
                .colorScheme(.dark)

                HStack(spacing: 20) {
                    Button(action: onCancel) {
                        Text("取消")
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(Theme.subtleWhite)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .stroke(Theme.faintWhite, lineWidth: 1)
                            )
                    }

                    Button(action: onConfirm) {
                        Text("添加")
                            .font(.system(size: 16, weight: .regular, design: .serif))
                            .foregroundColor(Theme.deepGreen)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 14)
                            .background(Theme.gold)
                            .clipShape(Capsule())
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    NavigationStack { ReminderSettingsView() }
}
