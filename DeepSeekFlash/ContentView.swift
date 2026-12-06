
import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: String
    let content: String
}

@MainActor
final class ChatModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var input = ""
    @Published var loading = false

    let server = "https://YOUR-BACKEND-URL"

    func send() async {
        let question = input.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !question.isEmpty, !loading else { return }

        messages.append(
            ChatMessage(role: "user", content: question)
        )

        input = ""
        loading = true

        defer { loading = false }

        do {
            let url = URL(string: "\(server)/chat")!
            var request = URLRequest(url: url)

            request.httpMethod = "POST"
            request.setValue(
                "application/json",
                forHTTPHeaderField: "Content-Type"
            )

            let history = messages.map {
                ["role": $0.role, "content": $0.content]
            }

            request.httpBody = try JSONSerialization.data(
                withJSONObject: ["messages": history]
            )

            let (data, _) = try await URLSession.shared.data(
                for: request
            )

            let result = try JSONDecoder().decode(
                ChatResponse.self,
                from: data
            )

            messages.append(
                ChatMessage(
                    role: "assistant",
                    content: result.reply
                )
            )

        } catch {
            messages.append(
                ChatMessage(
                    role: "assistant",
                    content: "Error: \(error.localizedDescription)"
                )
            )
        }
    }
}

struct ChatResponse: Decodable {
    let reply: String
}

struct ContentView: View {
    @StateObject private var chat = ChatModel()

    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVStack(spacing: 15) {
                        if chat.messages.isEmpty {
                            Text("DeepSeek Flash")
                                .font(.largeTitle.bold())
                                .padding(30)

                            Text("Your AI assistant")
                                .foregroundStyle(.secondary)
                        }

                        ForEach(chat.messages) { message in
                            HStack {
                                if message.role == "user" {
                                    Spacer()
                                }

                                Text(message.content)
                                    .padding()
                                    .background(
                                        message.role == "user"
                                        ? Color.blue
                                        : Color.gray.opacity(0.2)
                                    )
                                    .foregroundStyle(
                                        message.role == "user"
                                        ? .white : .primary
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 16
                                        )
                                    )

                                if message.role == "assistant" {
                                    Spacer()
                                }
                            }
                        }

                        if chat.loading {
                            ProgressView("DeepSeek is thinking...")
                        }
                    }
                    .padding()
                }

                HStack {
                    TextField(
                        "Message DeepSeek...",
                        text: $chat.input,
                        axis: .vertical
                    )
                    .textFieldStyle(.roundedBorder)

                    Button {
                        Task {
                            await chat.send()
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                    }
                    .disabled(chat.loading)
                }
                .padding()
            }
            .navigationTitle("DeepSeek")
        }
    }
}
