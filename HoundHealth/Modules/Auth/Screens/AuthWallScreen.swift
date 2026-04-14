//
//  AuthWallScreen.swift
//  HoundHealth
//
//  Created by Max Kelly on 8/4/2026.
//

import SwiftUI

struct AuthWallScreen: View {
    @State var viewModel: AuthWallViewModel
    @Environment(AppState.self) private var appState
    @State private var visibleWords: Set<Int> = []
    
    var body: some View {
        ZStack {
            Theme.Color.surface.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                WelcomeTextView
                Spacer()
                Controls.padding(.bottom, 16)
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private let words = ["WELCOME", "TO", "HOUND", "HEALTH"]
    
    @ViewBuilder
    private var WelcomeTextView: some View {
        VStack(spacing: 10) {
            ForEach(words.indices, id: \.self) { index in
                Text(words[index])
                    .font(Theme.Text.displayLarge)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        index == words.count - 1
                            ? AnyShapeStyle(Theme.primaryGradient)  // "HEALTH" gets the gradient
                            : AnyShapeStyle(Theme.Color.onSurface)
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .opacity(visibleWords.contains(index) ? 1 : 0)
                    .offset(y: visibleWords.contains(index) ? 0 : 20)
                    .animation(.easeOut(duration: 0.4), value: visibleWords)
            }.padding(.horizontal, 20)
        }.onAppear {
            for index in words.indices {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.15) {
                    visibleWords.insert(index)
                }
            }
        }
    }
    
    private var Controls: some View {
        NavigationLink("Continue with email", value: AuthRoute.emailAuth).buttonStyle(.primaryCTA)
        .padding(.horizontal, 24)
        .padding()
    }
}

#Preview {
    AuthWallScreen(viewModel: AuthWallViewModel())
        .environment(AppState())
}
