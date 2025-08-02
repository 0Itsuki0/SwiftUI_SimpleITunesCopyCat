//
//  Song.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/12.
//

import SwiftUI
import MusicKit

struct SongDetailView: View {
    @Environment(MusicManager.self) private var musicManager

    @State var song: Song
    @State private var tracks: MusicItemCollection<Track> = []
    @State private var related: (MusicItemCollection<Album>, MusicItemCollection<Song>) = ([], [])
    
    @State private var pickerSelection: Int = 0
    
    private let imageSize: CGFloat = 96

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading) {
                    HStack(spacing: 16) {
                        Group {
                            if let image = song.artwork?.image(width: imageSize, height: imageSize) {
                                image
                            } else {
                                Image(systemName: "music.note")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(.white)
                                    .padding()
                            }
                        }
                        .frame(width: imageSize, height: imageSize)
                        .background(.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text(song.albums?.first?.title ?? song.title)
                                .lineLimit(1)
                            Text(song.artistName)
                                .foregroundStyle(.gray)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(song.genreNames, id:\.self) { genre in
                                    Text(genre)
                                }
                                
                                if let releaseDate = song.releaseDate {
                                    HStack(spacing: 0) {
                                        Text("Released ")
                                        Text(releaseDate, style: .date)
                                    }
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(.gray)

                        }
                    }
                    
                    Picker(selection: $pickerSelection, content: {
                        Text("Songs")
                            .tag(0)
                        Text("Related")
                            .tag(1)
                    }, label: { })
                    .labelsHidden()
                    .pickerStyle(.segmented)

                }
                .listRowBackground(Color.clear)
            }
            .listSectionSeparator(.hidden)
            .listSectionMargins(.horizontal, 0)
            .listSectionMargins(.bottom, 0)

            if pickerSelection == 0 {
                TrackSectionView(tracks: tracks)
            } else {
                TopRelatedItemsView(artistName: song.artistName, related: self.related)
            }

        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        .task {
            do {
                let details = try await self.musicManager.getSongDetails(self.song)
                self.song = details.0
                if let album = details.1 {
                    self.tracks = album.tracks ?? [.song(self.song)]
                } else {
                    self.tracks = [.song(self.song)]
                }
                self.related = (details.2, details.3)
            } catch(let error) {
                self.musicManager.error = error
            }
        }

    }
}





struct SingleSongOverview: View {
    var item: Song
    
    var body: some View {
        HStack(spacing: 16) {
            let subtitle = if let albumTitle = item.albumTitle {
                "\(item.artistName) - \(albumTitle)"
            } else {
                "\(item.artistName) - \(item.title) - Single"
            }
            let imageSize: CGFloat = 56
            SingleItemOverview(
                artworkImage: item.artwork?.image(width: imageSize, height: imageSize),
                defaultImageName: "music.note",
                imageWidth: imageSize,
                imageHeight: imageSize,
                title: item.title,
                subTitle: subtitle,
            )
        }

    }
}


struct SongTopView: View {
    @Environment(MusicManager.self) private var musicManager
    var items: MusicItemCollection<Song>
    var title: String
    
    var body: some View {
        Section {
            let count = self.items.count
            let pageCount: Int = Int(ceil(Double(count) / 4))
            ScrollView(.horizontal, content: {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(0..<pageCount, id: \.self) { pageIndex in
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(0..<4, id: \.self) { itemIndex in
                                let index = pageIndex * 4 + itemIndex
                                if index < count {
                                    let item: Song = self.items[index]
                                    NavigationLink(destination: {
                                        SongDetailView(song: item)
                                            .environment(self.musicManager)
                                    }, label: {
                                        SingleSongOverview(item: item)
                                    })
                                }
                            }
                        }
                        .frame(width: 240)
                    }
                }
                .scrollTargetLayout()
            })
            .scrollTargetBehavior(.viewAligned)
            .listRowBackground(Color.clear)
            .scrollIndicators(.hidden)

        } header: {
            HStack {
                Text(self.title)
                    .lineLimit(1)
                
                Spacer()
                
                if self.items.hasNextBatch {
                    NavigationLink(destination: {
                        SongListView(items: self.items)
                            .environment(self.musicManager)
                    }, label: {
                        Text("See All \(Image(systemName: "chevron.right"))")
                    })
                }
            }
            
        }
        .listSectionMargins(.horizontal, 0)
        .listSectionSeparator(.hidden, edges: .top)

    }
}

extension SongListView {
    init(items:  MusicItemCollection<Song>) {
        self.batches = [items]
    }
}

struct SongListView: View {
    @Environment(MusicManager.self) private var musicManager
    @State var batches: Array<MusicItemCollection<Song>>

    var body: some View {
        List {
            ForEach(0..<batches.count, id: \.self) { batchIndex in
                let items: MusicItemCollection<Song> = batches[batchIndex]
                ForEach(0..<items.count, id: \.self) { index in
                    let item = items[index]

                    NavigationLink(destination: {
                        SongDetailView(song: item)
                            .environment(self.musicManager)
                    }, label: {
                        SingleSongOverview(item: item)
                    })
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowBackground(Color.clear)
                    .task {
                        guard batchIndex == batches.count - 1, index == items.count - 1, items.hasNextBatch else {
                            return
                        }
                            
                        do {
                            guard let nextBatch = try await items.nextBatch(limit: 10) else {
                                return
                            }
                            self.batches.append(nextBatch)
                        } catch(let error) {
                            self.musicManager.error = error
                        }
                    }
                }

                
            }
        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        .navigationTitle(batches.first?.title ?? "Songs")
        .navigationBarTitleDisplayMode(.inline)
    }
}
