//
//  GenrePickingSheet.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//


import SwiftUI
import MusicKit


struct GenrePickingSheet: View {
    @Binding var selectedGenre: Genre?
    
    @Environment(MusicManager.self) private var musicManager
    @Environment(\.dismiss) private var dismiss
    @State private var availableGenres: [Genre] = []
    
    
    var body: some View {
        NavigationStack {
            List {
                genreButton(nil)
                
                ForEach(availableGenres) { genre in
                    genreButton(genre)
                }
            }
            .contentMargins(.top, 8)
            .buttonStyle(.plain)
            .navigationTitle("Genres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .topBarTrailing, content: {
                    Button(action: {
                        dismiss()
                    }, label: {
                        Text("Cancel")
                    })
                })
            })
            .task {
                do {
                    let all = try await self.musicManager.listGenres()
//                    print(all)
                    // subGenres only
                    let filtered = all.filter({$0.parent != nil})
                    self.availableGenres = filtered.isEmpty ? all : filtered
                } catch (let error) {
                    self.musicManager.error = error
                }
            }
        }
    }
    
    private func genreButton(_ genre: Genre?) -> some View {
        
        Button(action: {
            self.selectedGenre = genre
            dismiss()
        }, label: {
            HStack {
                Text(genre?.name ?? "All Genres")
                
                Spacer()
                if genre == self.selectedGenre {
                    Image(systemName: "checkmark")
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                }
            }
            .contentShape(Rectangle())
        })
        .listRowInsets(.horizontal, 16)
    }
}
