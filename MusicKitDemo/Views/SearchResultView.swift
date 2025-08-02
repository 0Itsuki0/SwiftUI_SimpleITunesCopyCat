//
//  SearchResultView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit

struct SearchResultView: View {
    @Environment(MusicManager.self) private var musicManager
    @Binding var searchResult: MusicCatalogSearchResponse?
    
    var body: some View {
        List {
            if let searchResult = self.searchResult {
                let songs = searchResult.songs
                let albums = searchResult.albums
                let musicVideos = searchResult.musicVideos
                if !songs.isEmpty {
                    SongTopView(items: songs, title: "Songs")
                }
                
                if !albums.isEmpty {
                    AlbumTopView(items: albums, title: "Albums")
                }
    
                if !musicVideos.isEmpty {
                    MusicVideoTopView(items: musicVideos, title: "Music Videos")
                }
                
                if songs.isEmpty, albums.isEmpty, musicVideos.isEmpty {
                    Text("No search result available...")
                        .foregroundStyle(.gray)
                }
                
            } else {
                Text("Please enter a term to search for...")
                    .foregroundStyle(.gray)
            }
        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        
    }
}
