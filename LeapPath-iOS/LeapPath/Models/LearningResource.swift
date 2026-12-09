import Foundation

enum ResourceCategory: String, Codable, CaseIterable, Identifiable {
    case rap = "英文说唱"
    case writing = "正式短写"
    case aml = "AML／KYC"
    case hkicpa = "HKICPA"
    case jobs = "求职渠道"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .rap: return "music.mic"
        case .writing: return "pencil.and.list.clipboard"
        case .aml: return "shield.lefthalf.filled"
        case .hkicpa: return "graduationcap"
        case .jobs: return "briefcase"
        }
    }
}

struct LearningResource: Identifiable, Hashable {
    let id: String
    let category: ResourceCategory
    let title: String
    let detail: String
    let urlString: String?
    let minutesHint: String

    var url: URL? {
        guard let urlString, let u = URL(string: urlString) else { return nil }
        return u
    }
}
