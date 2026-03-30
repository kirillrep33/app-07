import SwiftUI

struct CorrectPanelView: View {
    let title: String
    let description: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 66)
                .fill(Color(red: 1, green: 240 / 255, blue: 70 / 255))
                .overlay(
                    RoundedRectangle(cornerRadius: 66)
                        .stroke(Color(red: 22 / 255, green: 140 / 255, blue: 224 / 255), lineWidth: 7)
                )

            VStack(spacing: 8) {
                Text("CORRECT!")
                    .font(.custom("Gilroy-Heavy", size: 40))
                    .foregroundColor(Color(red: 0 / 255, green: 111 / 255, blue: 1))
                    .padding(.top, 18)

                Image("Group 4")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 195, height: 185)
                    .padding(.top, -2)

                Text(title)
                    .font(.custom("Gilroy-Bold", size: 32))
                    .foregroundColor(Color(red: 30 / 255, green: 41 / 255, blue: 57 / 255))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .padding(.top, -6)

                Text(description)
                    .font(.custom("Gilroy-Medium", size: 16))
                    .foregroundColor(Color(red: 0 / 255, green: 111 / 255, blue: 1))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .lineLimit(4)
                    .minimumScaleFactor(0.8)
                    .padding(.top, -8)
            }
            .frame(width: 280)
        }
        .frame(width: 313, height: 384)
    }
}

