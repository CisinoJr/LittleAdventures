//
//  LittleAdventuresApp.swift
//  LittleAdventures
//
//  Created by Cisino Junior on 01/02/26.
//


import SwiftUI

@main
struct LittleAdventuresApp: App {
    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea()
        }
    }
}
