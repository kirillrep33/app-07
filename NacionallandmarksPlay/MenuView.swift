//
//  Menu.swift
//  NacionallandmarksPlay
//
//  Created by test on 30.03.2026.
//

import SwiftUI

struct MenuView: View {
    @State var screen:Int = 0
    @State private var selectedCategory: GameCategory = .architecture
    @State private var selectedMode: GameMode = .guessByImage
    @StateObject private var feedback = GameFeedbackManager()

    var body: some View {
        GeometryReader{geometry in
            if(screen == 0){
                ZStack{
                    Image("Main")
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack{
                        HStack{
                            Button(action:{
                                feedback.playButton()
                                screen = 1
                            }){
                                Image("settings")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                            }
                            .padding()
                            Spacer()
                            Button(action:{
                                feedback.playButton()
                                screen = 2
                            }){
                                Image("how to play")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                            }
                            .padding()
                        }
                        
                        Image("Group 1")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.8)
                        
                        
                        Button(action:{
                            feedback.playButton()
                            screen = 3
                        }){
                            Image("play")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.5)
                            
                        }
                        .offset(y:-geometry.size.width * 0.05)
                        Spacer()
                    }
                    
                }
            }
            if(screen == 1){
                ZStack{
                    Image("Settings-2")
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack{
                        HStack{
                            Button(action:{
                                feedback.playButton()
                                screen = 0
                            }){
                                Image("back button")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .padding(.leading)
                            Spacer()
                        }
                        
                        Image("Group 538")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.7)
                            .padding(.top,geometry.size.width * 0.1)
                        ZStack{
                            Image("Group 539")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                                .padding()
                            Button(action:{
                                feedback.playButton()
                                feedback.isSoundEnabled.toggle()
                                if feedback.isSoundEnabled {
                                    feedback.playThemeIfNeeded()
                                } else {
                                    feedback.stopTheme()
                                }
                            }){
                                Image(feedback.isSoundEnabled ? "on" : "off")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .offset(x:geometry.size.width * 0.3)
                        }
                        .padding(.top,geometry.size.width * 0.02)
                        ZStack{
                            Image("Group 540")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                                .padding()
                            Button(action:{
                                feedback.playButton()
                                feedback.isVibrationEnabled.toggle()
                            }){
                                Image(feedback.isVibrationEnabled ? "on" : "off")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .offset(x:geometry.size.width * 0.3)
                        }
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            if(screen == 2){
                ZStack{
                    Image("Settings-2")
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack{
                        HStack{
                            Button(action:{
                                feedback.playButton()
                                screen = 0
                            }){
                                Image("back button")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .padding(.leading)
                            Spacer()
                        }
                        
                        Image("Group 538-2")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.9)
                            
                        
                            Image("Group 539-2")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                                
                        Image("Group 540-2")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.9)
                        
                        Image("Group 541")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.9)
                        
                        Image("Group 542")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.9)
                        
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            
            if(screen == 3){
                ZStack{
                    Image("Choose category")
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack{
                        HStack{
                            Button(action:{
                                feedback.playButton()
                                screen = 0
                            }){
                                Image("back button")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .padding(.leading)
                            Spacer()
                        }
                        
                        Image("Group 543")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.6)
                        Spacer()
                        
                        Button(action:{
                            feedback.playButton()
                            selectedCategory = .architecture
                            screen = 4
                        }){
                            Image("arch card")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                        }
                        Spacer()
                        Button(action:{
                            feedback.playButton()
                            selectedCategory = .nature
                            screen = 4
                        }){
                            Image("natural card")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                        }
                        
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            
            if(screen == 4){
                ZStack{
                    Image("Choose game mode 1")
                        .resizable()
                        .ignoresSafeArea()
                    
                    VStack{
                        HStack{
                            Button(action:{
                                feedback.playButton()
                                screen = 3
                            }){
                                Image("back button")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width:geometry.size.width * 0.2)
                                
                            }
                            .padding(.leading)
                            Spacer()
                        }
                        
                        Image("Group 544")
                            .resizable()
                            .scaledToFit()
                            .frame(width:geometry.size.width * 0.6)
                        Spacer()
                            
                        Button(action:{
                            feedback.playButton()
                            selectedMode = .guessByImage
                            screen = 5
                        }){
                            Image("Guess by Image")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                        }
                        Spacer()
                        Button(action:{
                            feedback.playButton()
                            selectedMode = .guessByName
                            screen = 5
                        }){
                            Image("find image by name")
                                .resizable()
                                .scaledToFit()
                                .frame(width:geometry.size.width * 0.9)
                        }
                        
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            if(screen == 5){
                GameView(
                    category: selectedCategory,
                    mode: selectedMode,
                    onMenu: {
                        screen = 4
                    },
                    onHome: {
                        screen = 0
                    }
                )
            }
        }
        .environmentObject(feedback)
        .onAppear {
            feedback.playThemeIfNeeded()
        }
    }
}

#Preview {
    MenuView()
}
