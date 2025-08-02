//
//  TopRelatedItemsView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit

struct TopRelatedItemsView: View {
    var artistName: String
    var related: (MusicItemCollection<Album>, MusicItemCollection<Song>)

    var body: some View {
        let albums = related.0
        let songs = related.1
        if !albums.isEmpty {
            AlbumTopView(items: albums, title: "Top Albums by \(artistName)")
        }
        if !songs.isEmpty {
            SongTopView(items: songs, title: "Top Songs by \(artistName)")
        }
        
        if albums.isEmpty, songs.isEmpty {
            Text("No related items available...")
                .foregroundStyle(.gray)
        }

    }
}
