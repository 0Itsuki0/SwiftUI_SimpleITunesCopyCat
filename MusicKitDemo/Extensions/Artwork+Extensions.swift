//
//  Artwork+Extensions.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import MusicKit
import SwiftUI

extension Artwork {
    func image(width: CGFloat, height: CGFloat) -> ArtworkImage {
        return ArtworkImage(self, width: width, height: height)
    }
}
