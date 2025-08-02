//
//  MusicManager.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/06/26.
//


import SwiftUI
@preconcurrency import MusicKit


@Observable
class MusicManager {
    
    var authorizationStatus: MusicAuthorization.Status
    
    // Apple Music Subscription
    var musicSubscription: MusicSubscription? {
        didSet {
            if self.musicSubscription?.canBecomeSubscriber == true {
                self.showSubscription = true
            }
        }
    }
    var showSubscription: Bool = false
    
    var error: (any Error)? = nil {
        didSet {
            if let error = self.error {
                print(error)
                showError = true
            }
        }
    }
    
    var showError: Bool = false {
        didSet {
            if !showError {
                self.error = nil
            }
        }
    }

    
    // Player related
    private let musicPlayer = ApplicationMusicPlayer.shared
    var playerState = ApplicationMusicPlayer.shared.state
    
    var isPlaying: Bool {
        return playerState.playbackStatus == .playing
    }
    
    var isQueueSet: Bool {
        return !self.musicPlayer.queue.entries.isEmpty
    }

    var canPlay: Bool {
        return musicSubscription?.canPlayCatalogContent == true
    }
    
    
    private let requestLimit: Int? = 10

    init() {
        self.authorizationStatus = MusicAuthorization.currentStatus
        self.monitorSubscription()
    }
    
    
    private func monitorSubscription() {
        Task {
            self.musicSubscription = try await MusicSubscription.current
            for await subscription in MusicSubscription.subscriptionUpdates {
                self.musicSubscription = subscription
            }
        }
    }
    
    
    // fetch items from the user’s music library.
    // only work on real devices
    func getUserLibrary() async throws -> (MusicItemCollection<Song>, MusicItemCollection<Album>) {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }

        var songRequest = MusicLibraryRequest<Song>()
        songRequest.limit = self.requestLimit ?? 10
        songRequest.includeOnlyDownloadedContent = false
        let songResponse = try await songRequest.response()
        
        var albumRequest = MusicLibraryRequest<Album>()
        albumRequest.limit = self.requestLimit ?? 10
        albumRequest.includeOnlyDownloadedContent = false
        let albumResponse = try await albumRequest.response()
        return (songResponse.items, albumResponse.items)
    }
    
    
    // fetch music recommendations based on the user’s library and listening history.
    // Only work on real device and the user has to have an active Apple Music Subscription
    func getPersonalRecommendation() async throws -> MusicItemCollection<MusicPersonalRecommendation> {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }
        
        guard musicSubscription?.canBecomeSubscriber == false else {
            throw _Error.notSubscribed
        }

        var request = MusicPersonalRecommendationsRequest()
        request.limit = self.requestLimit ?? 10
        let response = try await request.response()

        return response.recommendations
    }
    
    // fetch albums, playlists or stations that the user has recently played.
    // Only work on real device and the user has to have an active Apple Music Subscription
    // MusicSubscription: https://developer.apple.com/documentation/musickit/musicsubscription
    func getRecentlyPlayed() async throws -> MusicItemCollection<RecentlyPlayedMusicItem> {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }
        guard musicSubscription?.canBecomeSubscriber == false else {
            throw _Error.notSubscribed
        }

        // same as MusicRecentlyPlayedRequest<RecentlyPlayedMusicItem>
        var request = MusicRecentlyPlayedContainerRequest()
        request.limit = self.requestLimit ?? 10
        let response = try await request.response()
        return response.items
    }
    
    
    func getSongDetails(_ song: Song) async throws -> (Song, Album?, MusicItemCollection<Album>, MusicItemCollection<Song>) {
        let detailed = try await song.with([.artists, .albums])
        var album = song.albums?.first
        if album != nil {
            album = try await album!.with([.tracks])
        }
        guard let artist = detailed.artists?.first else {
            return (detailed, album, [], [])
        }
        let (relatedAlbums, relatedSongs) = try await self.getArtistAlbumsSongs(artist)
        return (detailed, album, relatedAlbums, relatedSongs)
    }
    
    
    func getMusicVideoDetails(_ musicVideo: MusicVideo) async throws -> MusicVideo {
        let detailed = try await musicVideo.with([.genres, .moreInGenre, .moreByArtist])
        return detailed
    }
    
    func getAlbumDetails(_ album: Album) async throws -> (Album, MusicItemCollection<Album>, MusicItemCollection<Song>) {
        let detailed = try await album.with([.artists, .tracks, .genres])
        guard let artist = detailed.artists?.first else {
            return (detailed, [], [])
        }
        let (relatedAlbums, relatedSongs) = try await self.getArtistAlbumsSongs(artist)
        return (detailed, relatedAlbums, relatedSongs)
    }
    
    
    private func getArtistAlbumsSongs(_ artist: Artist) async throws -> (MusicItemCollection<Album>, MusicItemCollection<Song>) {
        let detailed = try await artist.with([.albums, .topSongs])
        let relatedAlbums = detailed.albums
        let relatedSongs = detailed.topSongs
        return (relatedAlbums ?? [], relatedSongs ?? [])
    }
    


    // fetch suggestions, for example, to show as the suggested searching terms as user entering, from the Apple Music catalog using a search term
    func getSearchSuggestion(_ term: String) async throws  -> [MusicCatalogSearchSuggestionsResponse.Suggestion] {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }

        // Not fetching top results
        var request = MusicCatalogSearchSuggestionsRequest(term: term, includingTopResultsOfTypes: [])
        request.limit = self.requestLimit
        let response = try await request.response()

        return response.suggestions
    }
    

    // fetch items from the Apple Music catalog using a search term.
    func search(_ term: String) async throws -> MusicCatalogSearchResponse {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }
        
        // uncomment necessary ones to include in the search response
        var searchRequest = MusicCatalogSearchRequest(term: term, types: [
            Album.self,
//            Artist.self,
//            Curator.self,
            MusicVideo.self,
//            Playlist.self,
//            RadioShow.self,
//            RecordLabel.self,
            Song.self,
//            Station.self,
        ])
        
        // when set to nil, default to 5
        searchRequest.limit = self.requestLimit
        searchRequest.includeTopResults = false
        let searchResponse = try await searchRequest.response()
        
        return searchResponse
    }
    
    
    
    // fetch the most popular items in the Apple Music catalog.
    // set genre to nil to fetch everything regardless of a genre
    func getTopCatalogChart(for genre: Genre?) async throws -> MusicCatalogChartsResponse {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }
        
        // A request that your app uses to fetch the most popular items in the Apple Music catalog.
        // uncomment cityTop or dailyGlobalTop to get corresponding entries in the response
        var request = MusicCatalogChartsRequest(
            genre: genre,
            kinds: [
//                .cityTop,
//                .dailyGlobalTop,
                .mostPlayed
            ],
            types: [Album.self, MusicVideo.self, Playlist.self, Song.self]
        )
        request.limit = self.requestLimit
        let response = try await request.response()
        return response
    }

    
    // list all genres available
    func listGenres() async throws -> [Genre] {
        // an alternative way of getting all genres.
        //
        // However, this approach will not have the `parent` property included.
        // ie: Genre(id: "27", name: "J-Pop") instead of `Genre(id: "27", name: "J-Pop", parent: Genre(id: "34", name: "Music"))`
        //
        // let genreRequest = MusicCatalogResourceRequest<Genre>()
        // let genreResponse = try await genreRequest.response()
        // print(genreResponse.items)

        let storefront = try await self.getMyStorefront()
        
        // Get Multiple Catalog Genres endpoint: https://developer.apple.com/documentation/applemusicapi/get-multiple-genres
        guard let url = URL(string: "https://api.music.apple.com/v1/catalog/\(storefront)/genres") else {
            throw _Error.urlCreationFailed
        }
        
        let request = MusicDataRequest(urlRequest: URLRequest(url: url))
        let response = try await request.response()
        
        // if success, the data array contains an array of Genre objects
        // (GenresResponse: https://developer.apple.com/documentation/applemusicapi/genresresponse)
        // ie: the data here will be a dictionary with key "data" and value [Genre]
        let data = response.data
        let decoded = try JSONDecoder().decode([String: [Genre]].self, from: data)
        let genres = decoded["data"] ?? []
        print(genres)
        return genres
    }
    
    
    // Fetch a storefront for a specific user
    private func getMyStorefront() async throws -> String {
        // a wrapper around the get user storefront endpoint: https://developer.apple.com/documentation/applemusicapi/get-a-user's-storefront
        // by creating an URL request to the https://api.music.apple.com/v1/me/storefront endpoint and parsing the response internally
        let storefrontCode = try await MusicDataRequest.currentCountryCode
        return storefrontCode
    }
    
    
    func requestForAuthorization() async {
        self.authorizationStatus = await MusicAuthorization.request()
    }
}



extension MusicManager {
    enum _Error: Error {
        case notAuthorized
        case urlCreationFailed
        case notSubscribed
    }
}


// MARK: Player Related
extension MusicManager {
    func pausePlayer() {
        self.musicPlayer.pause()
    }
    
    func resumePlayer() async throws {
        try await self.musicPlayer.play()
    }
    
    
    func startPlayer(_ track: Track) async throws {
        let queue = ApplicationMusicPlayer.Queue(for: [track], startingAt: track)
        try await self.startPlayer(queue)
    }
    
    func startPlayer(_ album: Album) async throws {
        let queue: ApplicationMusicPlayer.Queue = [album]
        try await self.startPlayer(queue)
    }
    
    private func startPlayer(_ queue: ApplicationMusicPlayer.Queue) async throws {
        guard self.authorizationStatus == .authorized else {
            throw _Error.notAuthorized
        }
        
        guard musicSubscription?.canPlayCatalogContent == true else {
            throw _Error.notSubscribed
        }
        
        self.musicPlayer.queue = queue
        try await self.musicPlayer.play()
    }
}
