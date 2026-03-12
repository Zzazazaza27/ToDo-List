import Foundation

struct TodoModel: Equatable, Identifiable {
    let id: Int64
    var title: String
    var description: String?
    var createdAt: Date
    var completed: Bool
}
