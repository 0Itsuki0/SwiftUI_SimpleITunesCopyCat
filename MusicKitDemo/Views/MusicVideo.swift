//
//  MusicVideo.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit


struct MusicVideoDetailView: View {
    @Environment(MusicManager.self) private var musicManager

    @State var musicVideo: MusicVideo
    
    private let imageWidth: CGFloat = 96
    private let imageHeight: CGFloat = 72

    @State private var pickerSelection: Int = 0

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading) {
                    HStack(alignment: .top,spacing: 16) {
                        Group {
                            if let image = musicVideo.artwork?.image(width: imageWidth, height: imageHeight) {
                                image
                            } else {
                                Image(systemName: "music.note.tv")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(.white)
                                    .padding()
                            }
                        }
                        .frame(width: imageWidth, height: imageHeight)
                        .background(.gray.opacity(0.4))
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text(musicVideo.title)
                                .lineLimit(1)
                            Text(musicVideo.artistName)
                                .foregroundStyle(.gray)
                                .lineLimit(1)
                        }
                    }
                    
                    Picker(selection: $pickerSelection, content: {
                        Text("Details")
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
                Section {
                    let genres = self.musicVideo.genreNames
                    let releaseDate = self.musicVideo.releaseDate
                    let duration = self.musicVideo.duration
                    
                    HStack(spacing: 16) {
                        VStack(alignment: .trailing) {
                            if !genres.isEmpty {
                                Text(genres.count == 1 ? "Genre" : "Genres")
                            }
                            if releaseDate != nil {
                                Text("Released")
                            }
                            
                            if duration != nil {
                                Text("Run Time")
                            }
                        }
                        .foregroundStyle(.black.opacity(0.8))
                        .fontWeight(.medium)

                        
                        VStack(alignment: .leading) {
                            if !genres.isEmpty {
                                Text(genres.joined(separator: ", "))
                                    .lineLimit(1)
                            }
                            
                            if let releaseDate = releaseDate {
                                Text(releaseDate, style: .date)
                            }
                            
                            if let duration = duration {
                                Text(duration.formattedDigits)
                                    .layoutPriority(1)
                            }
                        }
                        .foregroundStyle(.gray)

                    }
                    .listRowBackground(Color.clear)
                    .font(.caption)
                    
                }
                .listSectionMargins(.top, 0)

            } else {
                let moreByArtist = self.musicVideo.moreByArtist ?? []
                let moreInGenres = self.musicVideo.moreInGenre ?? []
                if !moreByArtist.isEmpty {
                    MusicVideoTopView(items: moreByArtist, title: "More by \(self.musicVideo.artistName)")
                }
                if !moreInGenres.isEmpty {
                    let title = if let name = self.musicVideo.genreNames.first  {
                        "Top Music Videos in \(name)"
                    } else {
                        "Top Music Videos"
                    }
                    MusicVideoTopView(items: moreInGenres, title: title)
                }
                
                if moreByArtist.isEmpty, moreInGenres.isEmpty {
                    Text("No related items available...")
                        .foregroundStyle(.gray)
                }

            }

        }
        .contentMargins(.top, 8)
        .buttonStyle(.plain)
        .task {
            do {
                self.musicVideo = try await self.musicManager.getMusicVideoDetails(self.musicVideo)
            } catch(let error) {
                self.musicManager.error = error
            }
        }

    }

}
struct MusicVideoTopView: View {
    @Environment(MusicManager.self) private var musicManager

    var items: MusicItemCollection<MusicVideo>
    var title: String
    
    private let imageWidth: CGFloat = 96
    private let imageHeight: CGFloat = 72

    var body: some View {
        Section {
            ScrollView(.horizontal, content: {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(self.items) { item in
                        
                        NavigationLink(destination: {
                            MusicVideoDetailView(musicVideo: item)
                                .environment(self.musicManager)
                        }, label: {
                            VStack(alignment: .center, spacing: 4) {
                                Group {
                                    if let image = item.artwork?.image(width: imageWidth, height: imageHeight) {
                                        image
                                    } else {
                                        Image(systemName: "music.note.tv")
                                            .resizable()
                                            .scaledToFit()
                                            .foregroundStyle(.white)
                                            .padding()
                                    }
                                }
                                .frame(width: imageWidth, height: imageHeight)
                                .background(.gray.opacity(0.4))
                                
                                VStack(alignment: .leading, spacing: 0, content: {
                                    Text("\(item.title)")
                                        .lineLimit(1)
                                    Text("\(item.artistName)")
                                        .foregroundStyle(.gray)
                                        .lineLimit(1)
                                })

                            }
                            .frame(width: imageWidth)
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
                        MusicVideoListView(items: self.items, imageWidth: imageWidth, imageHeight: imageHeight)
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



extension MusicVideoListView {
    init(items:  MusicItemCollection<MusicVideo>, imageWidth: CGFloat, imageHeight: CGFloat) {
        self.batches = [items]
        self.imageWidth = imageWidth
        self.imageHeight = imageHeight
    }
}

struct MusicVideoListView: View {
    @Environment(MusicManager.self) private var musicManager
    @State var batches: Array<MusicItemCollection<MusicVideo>>
    
    var imageWidth: CGFloat
    var imageHeight: CGFloat

    var body: some View {
        List {
            ForEach(0..<batches.count, id: \.self) { batchIndex in
                let items: MusicItemCollection<MusicVideo> = batches[batchIndex]
                ForEach(0..<items.count, id: \.self) { index in
                    
                    let musicVideo = items[index]
                    
                    NavigationLink(destination: {
                        MusicVideoDetailView(musicVideo: musicVideo)
                            .environment(self.musicManager)
                    }, label: {
                        SingleItemOverview(
                            artworkImage: musicVideo.artwork?.image(width: self.imageWidth, height: self.imageHeight),
                            defaultImageName: "music.note.tv",
                            imageWidth: imageWidth,
                            imageHeight: imageHeight,
                            title: musicVideo.title,
                            subTitle: musicVideo.artistName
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
        .navigationTitle(batches.first?.title ?? "Music Videos")
        .navigationBarTitleDisplayMode(.inline)
    }
}
