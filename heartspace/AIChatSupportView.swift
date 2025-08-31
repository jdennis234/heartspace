//
//  AIChatSupportView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct AIChatSupportView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var messageText = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    private let quickPrompts = [
        "I'm feeling sad today",
        "I want to break no contact",
        "I miss them so much",
        "How do I heal faster?",
        "I'm angry at myself",
        "I need motivation"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Chat messages area
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(dataManager.chatMessages, id: \.objectID) { message in
                                ChatBubbleView(message: message)
                                    .id(message.objectID)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 100)
                    }
                    .onChange(of: dataManager.chatMessages.count) { _ in
                        if let lastMessage = dataManager.chatMessages.last {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                proxy.scrollTo(lastMessage.objectID, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Quick prompt chips
                if dataManager.chatMessages.count <= 1 {
                    VStack(spacing: 12) {
                        Text("Quick Start")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            ForEach(quickPrompts, id: \.self) { prompt in
                                Button(action: {
                                    dataManager.addUserMessage(prompt)
                                }) {
                                    Text(prompt)
                                        .font(.caption)
                                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.white)
                                        .cornerRadius(16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 16)
                    .background(Color.gray.opacity(0.05))
                }
                
                // Message input area
                VStack(spacing: 0) {
                    Divider()
                    
                    HStack(spacing: 12) {
                        TextField("Type your message...", text: $messageText, axis: .vertical)
                            .textFieldStyle(PlainTextFieldStyle())
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(20)
                            .lineLimit(1...4)
                        
                        Button(action: sendMessage) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundColor(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : Color(red: 0.482, green: 0.820, blue: 0.800))
                        }
                        .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.white)
                }
            }
            .background(Color(red: 0.969, green: 0.796, blue: 0.698).opacity(0.1))
            .navigationTitle("AI Chat Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.482, green: 0.820, blue: 0.800))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Clear Chat") {
                            dataManager.clearChatHistory()
                        }
                        
                        Button("About AI Support") {
                            // Could show info about the AI support
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278))
                    }
                }
            }
        }
        .alert("Chat Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func sendMessage() {
        let trimmedMessage = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMessage.isEmpty else { return }
        
        do {
            dataManager.addUserMessage(trimmedMessage)
            messageText = ""
        } catch {
            errorMessage = "Couldn't send message. Try again."
            showError = true
        }
    }
}

struct ChatBubbleView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content ?? "")
                        .font(.body)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.482, green: 0.820, blue: 0.800),
                                    Color(red: 0.647, green: 0.847, blue: 0.694)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20)
                        .cornerRadius(4, corners: .topLeft)
                    
                    Text(formatTimestamp(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .padding(.trailing, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.white)
                            .frame(width: 24, height: 24)
                            .background(Color(red: 0.957, green: 0.843, blue: 0.404))
                            .clipShape(Circle())
                        
                        Text(message.content ?? "")
                            .font(.body)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(20)
                            .cornerRadius(4, corners: .topRight)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                    
                    Text(formatTimestamp(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .padding(.leading, 32)
                }
                
                Spacer()
            }
        }
    }
    
    private func formatTimestamp(_ timestamp: Date?) -> String {
        guard let timestamp = timestamp else { return "" }
        
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    AIChatSupportView()
        .environmentObject(DataManager.shared)
}
