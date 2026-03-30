import SwiftUI

struct GameContentView: View {
    @ObservedObject var viewModel: GameViewModel
    var onExitToMenu: () -> Void
    @EnvironmentObject private var feedback: GameFeedbackManager

    var body: some View {
        ZStack {
            Button(action: {
                feedback.playButton()
                onExitToMenu()
            }) {
                Image("button-close 1")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 75, height: 51)
            }
            .position(x: 58.5, y: 57.5)

            if viewModel.mode == .guessByImage {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 64 / 255, green: 149 / 255, blue: 239 / 255),
                                    Color(red: 29 / 255, green: 51 / 255, blue: 145 / 255)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black, lineWidth: 3)
                        )

                    Text(viewModel.questionTitle)
                        .font(.custom("Gilroy-Heavy", size: 24))
                        .foregroundColor(Color(red: 1, green: 215 / 255, blue: 100 / 255))
                        .multilineTextAlignment(.center)
                }
                .frame(width: 290, height: 60)
                .position(x: 196, y: 127)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 23)
                    .fill(Color(red: 1, green: 215 / 255, blue: 100 / 255))
                    .overlay(
                        RoundedRectangle(cornerRadius: 23)
                            .stroke(Color.black, lineWidth: 3)
                    )

                if viewModel.mode == .guessByImage {
                    Image(viewModel.currentLandmark?.assetName ?? "Container-3")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 313, height: 219)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    Text(viewModel.questionTitle.replacingOccurrences(of: "\n", with: " "))
                        .font(.custom("Gilroy-Heavy", size: 26))
                        .foregroundColor(Color(red: 29 / 255, green: 51 / 255, blue: 145 / 255))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .frame(width: 313, height: 219)
                }
            }
            .frame(width: 344, height: 246)
            .position(x: 197, y: 271)

            VStack(spacing: 4) {
                ForEach(Array(viewModel.answers.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: 4) {
                        ForEach(row) { option in
                            let imageName = viewModel.landmarkInfoByKey[option.landmarkKey]?.assetName
                            AnswerCardView(
                                text: option.title,
                                imageName: imageName,
                                mode: viewModel.mode,
                                isSelected: viewModel.markedAnswerIds.contains(option.id),
                                isWrong: viewModel.wrongAnswerId == option.id
                            ) {
                                feedback.playButton()
                                viewModel.tapAnswer(option)
                            }
                        }
                    }
                }
            }
            .position(x: 199.5, y: 603)

        }
        .onChange(of: viewModel.wrongAnswerId) { id in
            guard id != nil else { return }
            feedback.playError()
            feedback.vibrateErrorIfNeeded()
        }
        .onChange(of: viewModel.successfulTaps) { taps in
            guard taps > 0 else { return }
            feedback.playWin()
        }
    }
}

struct AnswerCardView: View {
    var text: String
    var imageName: String?
    var mode: GameMode
    var isSelected: Bool
    var isWrong: Bool
    var onTap: () -> Void
    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        Button(action: onTap) {
            ZStack {
                if isSelected {
                    Image("Group 545")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 70, height: 70)
                } else {
                    RoundedRectangle(cornerRadius: 23)
                        .fill(Color(red: 1, green: 215 / 255, blue: 100 / 255))
                        .overlay(
                            RoundedRectangle(cornerRadius: 23)
                                .stroke(Color.black, lineWidth: 2)
                        )
                        .frame(width: 70, height: 70)

                    if mode == .guessByImage {
                        Text(text)
                            .foregroundColor(Color(red: 30 / 255, green: 41 / 255, blue: 57 / 255))
                            .font(.custom("Gilroy-Bold", size: 11))
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .minimumScaleFactor(0.85)
                            .frame(width: 62, height: 56)
                    } else if let imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
            }
        }
        .offset(x: shakeOffset)
        .onChange(of: isWrong) { newValue in
            guard newValue else {
                shakeOffset = 0
                return
            }
            withAnimation(.easeInOut(duration: 0.06).repeatCount(4, autoreverses: true)) {
                shakeOffset = 6
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                shakeOffset = 0
            }
        }
    }
}

