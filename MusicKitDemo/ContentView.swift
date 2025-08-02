//
//  ContentView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/06/26.
//

import SwiftUI
import MusicKit

struct ContentView: View {
    @State private var musicManager = MusicManager()

    var body: some View {
        let status = musicManager.authorizationStatus

        Group {
            switch status {
            case .authorized:
                MainTabView()
                    .environment(self.musicManager)
            
            case .denied:
                ContentUnavailableView(label: {
                    Label("Access Denied", systemImage: "xmark.square")
                }, description: {
                    Text("The app doesn't have permission to access Music. Please grant the app access in Settings.")
                        .multilineTextAlignment(.center)
                })
            case .notDetermined:
                ContentUnavailableView(label: {
                    Label("Unknown Access", systemImage: "questionmark.app")
                }, description: {
                    Text("The app requires access to Music.")
                        .multilineTextAlignment(.center)
                }, actions: {
                    Button(action: {
                        Task {
                            await musicManager.requestForAuthorization()
                        }
                    }, label: {
                        Text("request access")
                    })

                })
            case .restricted:
                ContentUnavailableView(label: {
                    Label("Restricted Access", systemImage: "lock.square")
                }, description: {
                    Text("This device doesn't allow access to Music. Please update the permission in Settings.")
                        .multilineTextAlignment(.center)
                })
                
            @unknown default:
                ContentUnavailableView(label: {
                    Label("Unknown", systemImage: "ellipsis.rectangle")
                }, description: {
                    Text("Unknown authorization status.")
                        .multilineTextAlignment(.center)
                })

            }
        }
        
    }
}


