//
//  Album.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit


struct AlbumDetailView: View {
    @Environment(MusicManager.self) private var musicManager

    @State var album: Album
    @State private var related: (MusicItemCollection<Album>, MusicItemCollection<Song>) = ([], [])
    
    @State private var pickerSelection: Int = 0
    
    private let imageSize: CGFloat = 96

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading) {
                    HStack(spacing: 16) {
                        Group {
                            if let image = album.artwork?.image(width: imageSize, height: imageSize) {
                                image
                            } else {
                                Image(systemName: "music.pages")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(.white)
                                    .padding()
                            }
                        }
                        .frame(width: imageSize, height: imageSize)
                        .background(.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text(album.title)
                                .lineLimit(1)
                            Text(album.artistName)
                                .foregroundStyle(.gray)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(album.genreNames, id:\.self) { genre in
                                    Text(genre)
                                }
                                
                                if let releaseDate = album.releaseDate {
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
                let tracks = self.album.tracks ?? []
                TrackSectionView(tracks: tracks)
            } else {
                TopRelatedItemsView(artistName: album.artistName, related: self.related)
            }

        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        .task {
            do {
                let details = try await self.musicManager.getAlbumDetails(self.album)
                self.album = details.0
                self.related = (details.1, details.2)
            } catch(let error) {
                self.musicManager.error = error
            }
        }

    }

}

struct AlbumTopView: View {
    @Environment(MusicManager.self) private var musicManager

    var items: MusicItemCollection<Album>
    var title: String

    private let width: CGFloat = 72

    var body: some View {
        Section {
            ScrollView(.horizontal, content: {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(self.items) { item in
                        
                        NavigationLink(destination: {
                            AlbumDetailView(album: item)
                                .environment(self.musicManager)
                        }, label: {
                            VStack(alignment: .center, spacing: 4) {
                                Group {
                                    if let image = item.artwork?.image(width: width, height: width) {
                                        image
                                    } else {
                                        Image(systemName: "music.pages")
                                            .resizable()
                                            .scaledToFit()
                                            .foregroundStyle(.white)
                                            .padding()
                                    }
                                }
                                .frame(width: width, height: width)
                                .background(.gray.opacity(0.4))
                                
                                VStack(alignment: .leading, spacing: 0, content: {
                                    Text("\(item.title)")
                                        .lineLimit(1)
                                    Text("\(item.artistName)")
                                        .foregroundStyle(.gray)
                                        .lineLimit(1)
                                })

                            }
                            .frame(width: width)

                        })
                    }
                }
                .scrollTargetLayout()
            })
            .scrollTargetBehavior(.viewAligned)
            .listRowBackground(Color.clear)
            .scrollIndicators(.hidden)

        } header: {
            HStack {
                Text(title)
                    .lineLimit(1)

                Spacer()
                
                if self.items.hasNextBatch {
                    NavigationLink(destination: {
                        AlbumListView(items: self.items)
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


extension AlbumListView {
    init(items:  MusicItemCollection<Album>) {
        self.batches = [items]
    }
}

struct AlbumListView: View {
    @Environment(MusicManager.self) private var musicManager
    @State var batches: Array<MusicItemCollection<Album>>

    private let imageSize: CGFloat = 56

    var body: some View {
        List {
            ForEach(0..<batches.count, id: \.self) { batchIndex in
                let items: MusicItemCollection<Album> = batches[batchIndex]
                ForEach(0..<items.count, id: \.self) { index in
                    
                    let album = items[index]
                    
                    NavigationLink(destination: {
                        AlbumDetailView(album: album)
                            .environment(self.musicManager)
                    }, label: {
                        SingleItemOverview(
                            artworkImage: album.artwork?.image(width: imageSize, height: imageSize),
                            defaultImageName: "music.pages",
                            imageWidth: imageSize,
                            imageHeight: imageSize,
                            title: album.title,
                            subTitle: album.artistName
                        )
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
        .navigationTitle(batches.first?.title ?? "Albums")
        .navigationBarTitleDisplayMode(.inline)
    }
}

