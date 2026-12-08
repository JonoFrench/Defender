//
//  DeefenderApp.swift
//  Deefender
//
//  Created by Jonathan French on 26.04.26.
//

import SwiftUI

@main
struct DeefenderApp: App {
    @StateObject private var manager = GameManager()
//    @State private var manager = GameManager()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(manager)
            //            ContentView().environment(manager)
        }
    }
}
