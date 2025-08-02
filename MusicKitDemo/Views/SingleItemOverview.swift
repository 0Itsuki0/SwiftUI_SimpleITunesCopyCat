//
//  SingleItemView.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI
import MusicKit

struct SingleItemOverview: View {
    var artworkImage: ArtworkImage?
    var defaultImageName: String
    var imageWidth: CGFloat
    var imageHeight: CGFloat

    var title: String
    var subTitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            Group {
                if let image = self.artworkImage {
                    image
                } else {
                    Image(systemName: defaultImageName)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white)
                        .padding()
                }
            }
            .frame(width: imageWidth, height: imageHeight)
            .background(.gray.opacity(0.4))
            
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .lineLimit(1)
                Text(subTitle)
                    .foregroundStyle(.gray)
                    .lineLimit(1)

            }
        }

    }
}
