//
//  ContentView.swift
//  Clicker
//
//  Created by Ella Wang on 9/4/25.
//

import SwiftUI

struct Award: Identifiable {
    let id = UUID()
    let title: String
    let emoji: String
    let threshold: Int
}

// confetti piece
struct ConfettiPiece: Identifiable {
    let id = UUID()
    let emoji: String
    let x: CGFloat   // 0…1 (percentage of width)
    let delay: Double
}

struct ContentView: View {
    @State private var stirCount = 0
    @State private var message = "Let's start cooking! 🥣"

    // Confetti state
    @State private var confetti: [ConfettiPiece] = []
    @State private var confettiFalling = false

    // Awards
    let awards: [Award] = [
        .init(title: "Kitchen Rookie", emoji: "🧑‍🍳", threshold: 10),
        .init(title: "Sous Chef",      emoji: "🍲",   threshold: 25),
        .init(title: "Head Chef",      emoji: "👩‍🍳", threshold: 50)
    ]

    var earnedAwards: [Award] {
        awards.filter { stirCount >= $0.threshold }
    }

    var nextAward: Award? {
        awards.first(where: { stirCount < $0.threshold })
    }

    /// progress toward the next award
    var progressToNext: Double {
        guard let next = nextAward else { return 1.0 }
        let previousThreshold = awards.last(where: { $0.threshold <= stirCount })?.threshold ?? 0
        let span = max(1, next.threshold - previousThreshold)
        return Double(stirCount - previousThreshold) / Double(span)
    }

    var body: some View {
        ZStack {
            // background
            LinearGradient(colors: [
                Color.orange.opacity(0.20),
                Color.pink.opacity(0.18),
                Color.mint.opacity(0.18)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()


            //
            VStack {
                Spacer()

                VStack(spacing: 20) {
                    Text("Chef Clicker 🍳")
                        .font(.largeTitle.bold())

                    Text("Stirs: \(stirCount)")
                        .font(.title2)

                    Text(message)
                        .font(.headline)
                        .foregroundColor(.secondary)

                    // Tap button
                    Button(action: cookTap) {
                        Text("🍳")
                            .font(.system(size: 90))
                            .padding()
                            .background(
                                Circle().fill(Color.yellow.opacity(0.25))
                            )
                    }

                    // Award Status
                    VStack(spacing: 8) {
                        if let next = nextAward {
                            // Progress to next award
                            ProgressView(value: progressToNext)
                                .progressViewStyle(.linear)
                                .tint(.blue)
                                .frame(maxWidth: 260)

                            Text("Next Award at \(next.threshold): \(next.emoji) \(next.title)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            Text("All awards unlocked! 🎉")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        // Earned award emojis
                        HStack(spacing: 8) {
                            ForEach(awards) { a in
                                Text(a.emoji)
                                    .opacity(stirCount >= a.threshold ? 1 : 0.25)
                                    .overlay(
                                        Circle()
                                            .stroke(stirCount >= a.threshold ? Color.green.opacity(0.4) : Color.gray.opacity(0.2), lineWidth: 2)
                                            .frame(width: 30, height: 30)
                                    )
                            }
                        }
                        .padding(.top, 2)
                    }
                }
                .padding()

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Confetti (falls from the top)
            GeometryReader { geo in
                ForEach(confetti) { piece in
                    Text(piece.emoji)
                        .font(.system(size: 28))
                        .position(
                            x: geo.size.width * piece.x,
                            y: confettiFalling ? geo.size.height + 40 : -40
                        )
                        .opacity(confettiFalling ? 0 : 1)
                        .animation(
                            .easeOut(duration: 2.5) // try 2.0–3.5 for speed
                                .delay(piece.delay),
                            value: confettiFalling
                        )
                }
            }
            .allowsHitTesting(false)
        }
    }

    // MARK: - Game logic

    func cookTap() {
        stirCount += 1

        // Check for award unlock
        for award in awards {
            if stirCount == award.threshold {
                message = "Unlocked: \(award.emoji) \(award.title)!"
                triggerConfetti()
                return
            }
        }

        // Otherwise just a normal message
        message = "Keep stirring... 🥄"
    }

    // MARK: - Confetti

    func triggerConfetti() {
        // Build a small set of random emoji confetti
        let emojis = ["🎉","✨","🧁","🍓","⭐️","🥐","🍩","🎈"]
        var pieces: [ConfettiPiece] = []
        for _ in 0..<20 {
            let emoji = emojis.randomElement()!
            let x = CGFloat.random(in: 0.1...0.9)      // 10% to 90% of width
            let delay = Double.random(in: 0...0.25)    // stagger drops
            pieces.append(.init(emoji: emoji, x: x, delay: delay))
        }
        confetti = pieces

        // Start the fall animation
        confettiFalling = false
        DispatchQueue.main.async {
            confettiFalling = true
        }

        // Clean up after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            confetti.removeAll()
            confettiFalling = false
        }
    }
}

#Preview {
    ContentView()
}
