import Foundation
import GitProviderModel

/// The GitLab payloads shared by several repositories, and their mapping to the domain models.
struct GitlabUserDTO: Decodable, Sendable {
    let id: Int
    let username: String
    let name: String?
    let avatarURL: String?
    let webURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case name
        case avatarURL = "avatar_url"
        case webURL = "web_url"
    }

    var model: GitUser {
        GitUser(id: id, username: username, name: name, avatarURL: avatarURL, webURL: webURL)
    }
}

struct GitlabMilestoneDTO: Decodable, Sendable {
    let id: Int
    let iid: Int
    let title: String
    let description: String?
    let state: String
    let dueDate: String?
    let startDate: String?
    let webURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case iid
        case title
        case description
        case state
        case dueDate = "due_date"
        case startDate = "start_date"
        case webURL = "web_url"
    }

    var model: GitMilestone {
        GitMilestone(
            id: id,
            number: iid,
            title: title,
            description: description,
            state: state == "closed" ? .closed : .open,
            dueDate: dueDate,
            startDate: startDate,
            webURL: webURL
        )
    }
}
