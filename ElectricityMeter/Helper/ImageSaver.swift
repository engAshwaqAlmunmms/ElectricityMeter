//
//  ImageSaver.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 20.09.2024.
//

import Foundation
import SwiftUI

class ImageSaver: NSObject {
    
    func save(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, nil, nil)
    }
}
