import Foundation

final class TodoEditInteractor: TodoEditInteractorProtocol {
    weak var output: TodoEditInteractorOutputProtocol?

    private let queue: OperationQueue
    private let storage: TodoStorageProtocol

    init(storage: TodoStorageProtocol = TodoStorage()) {
        let q = OperationQueue()
        q.name = "TodoEditInteractorQueue"
        q.qualityOfService = .userInitiated
        self.queue = q
        self.storage = storage
    }

    func create(title: String, description: String?) {
        output?.didSetLoading(true)
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.createTodo(title: title, description: description) { result in
                DispatchQueue.main.async {
                    self.output?.didSetLoading(false)
                    switch result {
                    case .success:
                        self.output?.didSave()
                    case .failure(let error):
                        self.output?.didFail(error)
                    }
                }
            }
        }
    }

    func update(id: Int64, title: String, description: String?, completed: Bool) {
        output?.didSetLoading(true)
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.updateTodo(id: id, title: title, description: description, completed: completed) { result in
                DispatchQueue.main.async {
                    self.output?.didSetLoading(false)
                    switch result {
                    case .success:
                        self.output?.didSave()
                    case .failure(let error):
                        self.output?.didFail(error)
                    }
                }
            }
        }
    }
}
