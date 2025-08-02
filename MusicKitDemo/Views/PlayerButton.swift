//
//  PlayerButton.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit

struct PlayerButton: View {
    @Environment(MusicManager.self) private var musicManager
    var body: some View {
        if musicManager.isQueueSet {
            Button(action: {
                if musicManager.isPlaying {
                    musicManager.pausePlayer()
                } else {
                    Task {
                        do {
                            try await musicManager.resumePlayer()
                        } catch (let error) {
                            self.musicManager.error = error
                        }
                    }
                }
                
            }, label: {
                Image(systemName: musicManager.isPlaying ? "pause.fill" : "play.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .padding(.all, 4)
                    .contentShape(Rectangle())
            })
        }
    }
}
