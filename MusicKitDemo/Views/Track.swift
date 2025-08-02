//
//  Track.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit


struct TrackSectionView: View {
    var tracks: MusicItemCollection<Track>

    var body: some View {
        Section {
            ForEach(0..<tracks.count, id:\.self) { index in
                let track = tracks[index]
                SingleTrackView(track: track, index: index)
                    .listRowBackground(Color.clear)
            }
        }

    }
}

struct SingleTrackView: View {
    @Environment(MusicManager.self) private var musicManager
    
    var track: Track
    var index: Int
    
    var body: some View {
        HStack {
            Text("\(index+1)")
                .padding(.trailing, 4)
            
            Text(track.title)
                .fontWeight(.medium)
                .lineLimit(1)
            
            Spacer()
            if let duration = track.duration {
                Text(duration.formattedDigits)
                    .layoutPriority(1)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if self.musicManager.musicSubscription?.canPlayCatalogContent == true {
                Task {
                    do {
                        try await self.musicManager.startPlayer(self.track)
                    } catch(let error) {
                        self.musicManager.error = error
                    }
                }
            }
        }

    }
}
