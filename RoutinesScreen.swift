import SwiftUI
import SwiftData
import UserNotifications

struct RoutinesScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Routine.title) private var routines: [Routine]
    @State private var title = ""
    @State private var coordinate = ""
    @State private var time = Date.now
    @State private var repeatWeekly = false
    @State private var selectedDays: Set<Int> = [2,3,4,5,6]
    private let dayLabels = [(1,"Sun"),(2,"Mon"),(3,"Tue"),(4,"Wed"),(5,"Thu"),(6,"Fri"),(7,"Sat")]
    @State private var permissionMessage: String?

    var body: some View {
        List {
            Section("Create routine") {
                TextField("Routine name", text: $title)
                TextField("Latitude, longitude", text: $coordinate).textInputAutocapitalization(.never).autocorrectionDisabled()
                DatePicker("Notification time", selection: $time, displayedComponents: .hourAndMinute)
                Toggle("Repeat weekly", isOn: $repeatWeekly)
                if repeatWeekly {
                    HStack {
                        ForEach(dayLabels, id: \.0) { day in
                            Button(day.1) {
                                if selectedDays.contains(day.0) { selectedDays.remove(day.0) }
                                else { selectedDays.insert(day.0) }
                            }
                            .font(.caption.bold())
                            .padding(7)
                            .background(selectedDays.contains(day.0) ? Color.white.opacity(0.25) : Color.clear, in: Circle())
                        }
                    }
                }
                Button("Save routine") {
                    guard let point = try? CoordinateCodec.parse(coordinate), !title.isEmpty else { return }
                    let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
                    let item = Routine(title: title, point: point, hour: parts.hour ?? 9, minute: parts.minute ?? 0, repeatDays: repeatWeekly ? selectedDays.sorted() : [])
                    context.insert(item); title = ""; coordinate = ""
                }
            }
            Section("Scheduled routines") {
                if routines.isEmpty { Text("No routines configured.").foregroundStyle(.secondary) }
                ForEach(routines) { routine in
                    VStack(alignment: .leading, spacing: 5) {
                        Toggle(routine.title, isOn: Binding(
                            get: { routine.enabled },
                            set: { enabled in
                                routine.enabled = enabled
                                Task {
                                    if enabled {
                                        do { try await RoutineScheduler.requestPermission(); try await RoutineScheduler.schedule(routine) }
                                        catch { await MainActor.run { permissionMessage = error.localizedDescription; routine.enabled = false } }
                                    } else { RoutineScheduler.cancel(routine) }
                                }
                            }))
                        Text("\(String(format: "%02d:%02d", routine.startHour, routine.startMinute)) · \(CoordinateCodec.decimal(routine.point))")
                            .font(.caption).foregroundStyle(.secondary)
                        Text("Reminder only: iOS does not permit a routine to silently change system GPS or reliably launch location playback in the background.")
                            .font(.caption2).foregroundStyle(.orange)
                    }
                }.onDelete { offsets in
                    offsets.map { routines[$0] }.forEach { RoutineScheduler.cancel($0); context.delete($0) }
                }
            }
        }.navigationTitle("Scheduled routines")
            .alert("Routine", isPresented: Binding(get: { permissionMessage != nil }, set: { if !$0 { permissionMessage = nil } })) {
                Button("OK") { permissionMessage = nil }
            } message: { Text(permissionMessage ?? "") }
    }
}
