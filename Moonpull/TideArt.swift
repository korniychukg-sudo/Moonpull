import SwiftUI

// Loads and caches PNGs from the folder-reference "Art" group.
final class TideArtLibrary {
    static let shared = TideArtLibrary()
    private var cache: [String: UIImage] = [:]

    func image(_ name: String) -> UIImage? {
        if let c = cache[name] { return c }
        guard let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Art"),
              let img = UIImage(contentsOfFile: url.path) else { return nil }
        cache[name] = img
        return img
    }
}

// A convenience view that shows an Art image, or a soft placeholder gradient.
struct ArtImage: View {
    let name: String
    var body: some View {
        if let ui = TideArtLibrary.shared.image(name) {
            Image(uiImage: ui).resizable()
        } else {
            LinearGradient(colors: [Tide.sea, Tide.nightDeep], startPoint: .top, endPoint: .bottom)
        }
    }
}
