//
//  GameView.swift
//  NacionallandmarksPlay
//
//  Created by test on 30.03.2026.
//

import SwiftUI

struct GameView: View {
    private let baseWidth: CGFloat = 394
    private let baseHeight: CGFloat = 853
    @StateObject private var viewModel: GameViewModel
    @EnvironmentObject private var feedback: GameFeedbackManager
    private let onMenu: () -> Void
    private let onHome: () -> Void

    init(
        category: GameCategory,
        mode: GameMode,
        onMenu: @escaping () -> Void = {},
        onHome: @escaping () -> Void = {}
    ) {
        _viewModel = StateObject(wrappedValue: GameViewModel(category: category, mode: mode))
        self.onMenu = onMenu
        self.onHome = onHome
    }

    var body: some View {
        GeometryReader { geometry in
            content(in: geometry.size)
        }
    }

    @ViewBuilder
    private func content(in size: CGSize) -> some View {
        let scale = verticalScale(for: size)
        let horizontalScale = horizontalScale(for: size, scale: scale)

        ZStack {
            if !viewModel.showWinScreen {
                Image(viewModel.category.backgroundAsset)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }

            scaledGameLayer(size: size, horizontalScale: horizontalScale, scale: scale)

            if viewModel.showCorrectPanel && !viewModel.showWinScreen {
                Color(red: 4 / 255, green: 26 / 255, blue: 56 / 255, opacity: 0.82)
                    .ignoresSafeArea()
            }

            scaledCorrectPanelLayer(size: size, horizontalScale: horizontalScale, scale: scale)

            if viewModel.showWinScreen {
                WinScreen(
                    correctAnswers: viewModel.successfulTaps,
                    timePlayed: viewModel.formattedElapsedTime,
                    onMenu: {
                        viewModel.restartGame()
                        onMenu()
                    },
                    onRestart: viewModel.restartGame,
                    onHome: {
                        viewModel.restartGame()
                        onHome()
                    }
                )
                .frame(width: size.width, height: size.height)
            }
        }
        .onChange(of: viewModel.showWinScreen) { isWin in
            guard isWin else { return }
            feedback.playWin()
        }
    }

    @ViewBuilder
    private func scaledGameLayer(size: CGSize, horizontalScale: CGFloat, scale: CGFloat) -> some View {
        if !viewModel.showWinScreen {
            GameContentView(
                viewModel: viewModel,
                onExitToMenu: onMenu
            )
                .frame(width: baseWidth, height: baseHeight)
                .scaleEffect(x: horizontalScale, y: scale)
                .frame(width: baseWidth * horizontalScale, height: baseHeight * scale)
                .position(x: size.width / 2, y: size.height / 2)
        }
    }

    @ViewBuilder
    private func scaledCorrectPanelLayer(size: CGSize, horizontalScale: CGFloat, scale: CGFloat) -> some View {
        if viewModel.showCorrectPanel && !viewModel.showWinScreen, let info = viewModel.lastCorrectLandmark {
            ZStack(alignment: .topLeading) {
                CorrectPanelView(
                    title: info.title.replacingOccurrences(of: "\n", with: " "),
                    description: info.description
                )
                .position(x: 196.5, y: 398)
                .onTapGesture {
                    viewModel.closeCorrectPanel()
                }
            }
            .frame(width: baseWidth, height: baseHeight)
            .scaleEffect(x: horizontalScale, y: scale)
            .frame(width: baseWidth * horizontalScale, height: baseHeight * scale)
            .position(x: size.width / 2, y: size.height / 2)
        }
    }

    private func verticalScale(for size: CGSize) -> CGFloat {
        let widthScale = size.width / baseWidth
        let heightScale = size.height / baseHeight
        return min(widthScale, heightScale)
    }

    private func horizontalScale(for size: CGSize, scale: CGFloat) -> CGFloat {
        let widthScale = size.width / baseWidth
        let isSELike = size.height <= 840
        if isSELike {
            return min(widthScale, scale * 1.12)
        }
        return scale
    }
}

#Preview {
    GameView(category: .architecture, mode: .guessByImage)
        .environmentObject(GameFeedbackManager())
}
