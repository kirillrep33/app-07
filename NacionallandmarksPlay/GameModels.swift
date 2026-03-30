import Foundation

enum GameCategory: String {
    case architecture
    case nature

    var backgroundAsset: String {
        switch self {
        case .architecture: return "bg-1"
        case .nature: return "bg-2"
        }
    }
}

enum GameMode: String {
    case guessByImage
    case guessByName
}

struct LandmarkInfo {
    let key: String
    let title: String
    let description: String
    let assetName: String
}

struct LandmarkOption: Identifiable {
    let id: String
    let title: String
    let landmarkKey: String
}

