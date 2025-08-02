//
//  FeaturedMusicView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import MusicKit
import SwiftUI


struct FeaturedMusicView: View {
    @Environment(MusicManager.self) private var musicManager
    
    @State private var selectedGenre: Genre? = nil
    @State private var showGenrePickingSheet: Bool = false
    
    @State private var mostPlayedAlbumChart: MusicCatalogChart<Album>?
    @State private var mostPlayedMusicVideoChart: MusicCatalogChart<MusicVideo>?
    @State private var mostPlayedSongChart: MusicCatalogChart<Song>?
    
    // not used in this demo
//    @State private var mostPlayedPlaylistChart: MusicCatalogChart<Playlist>?
//    @State private var dailyGlobalTopPlaylistChart: MusicCatalogChart<Playlist>?
//    @State private var cityTopPlaylistChart: MusicCatalogChart<Playlist>?

    @State private var isLoading: Bool = false
    @State private var showSubscriptionSheet: Bool = false
    
    var body: some View {
        List {
            if musicManager.showSubscription {
                HStack {
                    Button(action: {
                        showSubscriptionSheet = true
                    }, label: {
                        Text("Subscribe to Apple Music")
                            .contentShape(Rectangle())
                    })
                    
                    Spacer()
                    
                    Button(action: {
                        musicManager.showSubscription = false
                    }, label: {
                        Image(systemName: "xmark")
                            .contentShape(Rectangle())
                    })
                                }
                .fontWeight(.semibold)
                .padding(.vertical, 8)
                .foregroundStyle(.white)
                .listRowBackground(Color.pink)
            }
            
            if let mostPlayedSongChart = self.mostPlayedSongChart {
                SongTopView(items: mostPlayedSongChart.items, title: mostPlayedSongChart.title)
            }
            
            if let mostPlayedAlbumChart = self.mostPlayedAlbumChart {
                AlbumTopView(items: mostPlayedAlbumChart.items, title: mostPlayedAlbumChart.title)
            }
            
            if let mostPlayedMusicVideoChart = self.mostPlayedMusicVideoChart {
                MusicVideoTopView(items: mostPlayedMusicVideoChart.items, title: mostPlayedMusicVideoChart.title)
            }
        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        .sheet(isPresented: $showGenrePickingSheet, content: {
            GenrePickingSheet(selectedGenre: $selectedGenre)
        })
        .navigationTitle("Featured Music")
        .navigationBarTitleDisplayMode(.large)
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing, content: {
                Button(action: {
                    self.showGenrePickingSheet = true
                }, label: {
                    Text("Genre")
                })
            })

            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            
            ToolbarItem(placement: .topBarTrailing, content: {
                PlayerButton()
            })

        })
        .onAppear {
            self.getTopCatalogChart()
        }
        .onChange(of: self.selectedGenre, {
            self.getTopCatalogChart()
        })
        .musicSubscriptionOffer(isPresented: $showSubscriptionSheet, options: .default)
        .disabled(isLoading)
        
    }
    
    private func getTopCatalogChart() {
        self.isLoading = true
        Task {
            do {
                let response = try await self.musicManager.getTopCatalogChart(for: self.selectedGenre)
                self.mostPlayedSongChart = response.songCharts.first(where: {$0.kind == .mostPlayed})
                self.mostPlayedAlbumChart = response.albumCharts.first(where: {$0.kind == .mostPlayed})
                self.mostPlayedMusicVideoChart = response.musicVideoCharts.first(where: {$0.kind == .mostPlayed})
                
                // not used in this demo
//                self.mostPlayedPlaylistChart = response.playlistCharts.first(where: {$0.kind == .mostPlayed})
//                self.dailyGlobalTopPlaylistChart = response.playlistCharts.first(where: {$0.kind == .dailyGlobalTop})
//                self.cityTopPlaylistChart = response.playlistCharts.first(where: {$0.kind == .cityTop})

            } catch(let error) {
                self.musicManager.error = error
            }
            self.isLoading = false
        }
    }
}

