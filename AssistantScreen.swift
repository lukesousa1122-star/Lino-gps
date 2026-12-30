import SwiftUI

struct AssistantScreen: View {
    @State private var messages = [AssistantMessage(role: "Juno", text: "Hi. I can help with coordinates, routes, map usage and GPS troubleshooting.")]
    @State private var input = ""
    @State private var busy = false
    private let service = AIService()
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(messages) { message in
                            HStack {
                                if message.role == "Juno" {
                                    Text(message.text).padding(12).background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                                    Spacer(minLength: 35)
                                } else {
                                    Spacer(minLength: 35)
                                    Text(message.text).padding(12).background(.blue.opacity(0.3), in: RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }.padding()
                }
                HStack {
                    TextField("Ask Juno…", text: $input, axis: .vertical).lineLimit(1...4).textFieldStyle(.roundedBorder)
                    Button { Task { await send() } } label: { Image(systemName: "arrow.up.circle.fill").font(.largeTitle) }.disabled(input.trimmingCharacters(in: .whitespaces).isEmpty || busy)
                }.padding()
            }.navigationTitle("Juno Assistant")
        }
    }
    private func send() async {
        let prompt = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        messages.append(.init(role: "You", text: prompt)); input = ""; busy = true
        defer { busy = false }
        do { messages.append(.init(role: "Juno", text: try await service.reply(to: prompt))) }
        catch { messages.append(.init(role: "Juno", text: "I couldn't reach the assistant service: \(error.localizedDescription)")) }
    }
}
