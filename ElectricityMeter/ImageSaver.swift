//
//  ImageSaver.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 20.09.2024.
//

import Foundation
import SwiftUI

class ImageSaver: NSObject {
    var completionHandler: ((Error?) -> Void)?
    
    func save(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(imageSaved(_:didFinishSavingWithError:contextInfo:)), nil)
    }
    
    @objc private func imageSaved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        completionHandler?(error)
    }
}
