import SwiftUI

struct WinScreen: View {
    var correctAnswers: Int
    var timePlayed: String
    var onMenu: () -> Void
    var onRestart: () -> Void
    var onHome: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let widthScale = geometry.size.width / 394
            let heightScale = geometry.size.height / 853
            let contentScale = min(widthScale, heightScale)

            ZStack {
                Image("bg")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .ignoresSafeArea()

                ZStack {
                    Image("win configuration")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 335, height: 603)
                        .position(x: 196.5, y: 372.5)

                    StatFrameView(
                        iconName: "Group 4",
                        title: "Correct Answer",
                        value: "\(correctAnswers)"
                    )
                    .position(x: 197, y: 513)

                    StatFrameView(
                        iconName: "timer",
                        title: "Time Played",
                        value: timePlayed
                    )
                    .position(x: 197, y: 587)

                    HStack(spacing: 11) {
                        ActionButtonView(backgroundColor: Color(red: 1, green: 215 / 255, blue: 100 / 255), iconName: "menu", onTap: onMenu)
                        ActionButtonView(backgroundColor: Color(red: 1, green: 100 / 255, blue: 100 / 255), iconName: "restart", onTap: onRestart)
                        ActionButtonView(backgroundColor: Color(red: 1, green: 215 / 255, blue: 100 / 255), iconName: "home", onTap: onHome)
                    }
                    .position(x: 197, y: 728)
                }
                .frame(width: 394, height: 853)
                .scaleEffect(contentScale)
                .frame(width: 394 * contentScale, height: 853 * contentScale)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
        }
        .ignoresSafeArea()
    }
}

struct StatFrameView: View {
    var iconName: String
    var title: String
    var value: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 23)
                .fill(Color(red: 1, green: 215 / 255, blue: 100 / 255))
                .overlay(
                    RoundedRectangle(cornerRadius: 23)
                        .stroke(Color.black, lineWidth: 3)
                )
                .frame(width: 258, height: 64)

            HStack {
                Image(iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 47, height: 45)

                Text(title)
                    .font(.custom("Gilroy-Medium", size: 16))
                    .foregroundColor(Color(red: 0, green: 111 / 255, blue: 1))

                Spacer()

                Text(value)
                    .font(.custom("Gilroy-Heavy", size: 44))
                    .foregroundColor(Color(red: 48 / 255, green: 1, blue: 124 / 255))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: 228)
        }
    }
}

struct ActionButtonView: View {
    var backgroundColor: Color
    var iconName: String
    var onTap: () -> Void = {}
    @EnvironmentObject private var feedback: GameFeedbackManager

    var body: some View {
        Button(action: {
            feedback.playButton()
            onTap()
        }) {
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 98, height: 97)
                

                
        }
    }
}

