//
// ImageLoader.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit
import UIKit

protocol ImageLoaderProtocol: Sendable {
    func image(for url: URL) async -> UIImage?
}

final class ImageLoader: ImageLoaderProtocol, @unchecked Sendable {
    private let network: NetworkServicing
    private let cache = NSCache<NSURL, UIImage>()

    init(network: NetworkServicing) {
        self.network = network
    }

    func image(for url: URL) async -> UIImage? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        guard
            let data = try? await network.requestData(url: url.absoluteString),
            let image = UIImage(data: data)
        else {
            return nil
        }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}
