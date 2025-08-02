//
//  MainTabView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit

struct MainTabView: View {
    @Environment(MusicManager.self) private var musicManager
    
    // for search
    @State private var text: String = ""
    @State private var suggestions: [MusicCatalogSearchSuggestionsResponse.Suggestion] = []
    @State private var searchResult: MusicCatalogSearchResponse?
    @FocusState private var searchFocused
    @State private var isSearching: Bool = false
    
    var body: some View {
        @Bindable var musicManager = self.musicManager
        TabView {
            Tab("Featured", systemImage: "music.note.list") {
                NavigationStack {
                    FeaturedMusicView()
                        .environment(self.musicManager)
                }
            }
            Tab(role: .search) {
                NavigationStack {
                    SearchResultView(searchResult: $searchResult)
                        .environment(self.musicManager)
                        .onAppear {
                            searchFocused = true
                        }
                }
            }
        }
        .alert("Oops!", isPresented: $musicManager.showError, actions: {
            Button(action: {
                musicManager.showError = false
            }, label: {
                Text("OK")
            })
        }, message: {
            Text("\(musicManager.error?.localizedDescription ?? "Unknown Error")")
        })
        .onChange(of: text, {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {return}
            Task {
                do {
                    self.suggestions = try await self.musicManager.getSearchSuggestion(trimmed)
                } catch (let error) {
                    // not displaying suggestion errors
                    print(error)
                }
            }
        })
        .searchable(text: $text)
        .searchFocused($searchFocused)
        .searchSuggestions {
            ForEach(suggestions) { suggestion in
                Text(suggestion.displayTerm)
                    .searchCompletion(suggestion.searchTerm)
            }
        }
        .onSubmit(of: .search) {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {return}
            self.isSearching = true
            Task {
                do {
                    self.searchResult = try await self.musicManager.search(trimmed)
                    self.text = ""
                    self.suggestions = []
                } catch (let error) {
                    self.musicManager.error = error
                }
                self.isSearching = false
            }
        }
        .disabled(self.isSearching)
    }
}

