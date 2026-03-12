import Foundation

final class TodoListInteractor: TodoListInteractorProtocol {
    weak var output: TodoListInteractorOutputProtocol?

    private let queue: OperationQueue
    private let storage: TodoStorageProtocol
    private let api: DummyJSONClient
    private let userDefaults: UserDefaults

    private let seededKey = "didSeedDummyTodos"

    init(
        queue: OperationQueue = {
            let q = OperationQueue()
            q.name = "TodoListInteractorQueue"
            q.qualityOfService = .userInitiated
            return q
        }(),
        storage: TodoStorageProtocol = TodoStorage(),
        api: DummyJSONClient = DummyJSONClient(),
        userDefaults: UserDefaults = .standard
    ) {
        self.queue = queue
        self.storage = storage
        self.api = api
        self.userDefaults = userDefaults
    }

    func loadInitialTodosIfNeeded() {
        guard userDefaults.bool(forKey: seededKey) == false else { return }

        DispatchQueue.main.async { [weak self] in
            self?.output?.didSetLoading(true)
        }

        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.api.fetchTodos { [weak self] (result: Result<[DummyJSONClient.Todo], Error>) in
                guard let self = self else { return }
                switch result {
                case .success(let remote):
                    self.storage.upsertRemoteTodos(remote) { saveResult in
                        DispatchQueue.main.async {
                            switch saveResult {
                            case .success:
                                self.userDefaults.set(true, forKey: self.seededKey)
                                self.fetchTodos(query: nil)
                            case .failure(let error):
                                self.output?.didFail(error: error)
                            }
                        }
                    }
                case .failure(let error):
                    DispatchQueue.main.async {
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }

    func fetchTodos(query: String?) {
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.fetchTodos(query: query) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let todos):
                        self.output?.didLoad(todos: todos)
                    case .failure(let error):
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }

    func createTodo(title: String, description: String?) {
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.createTodo(title: title, description: description) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.fetchTodos(query: nil)
                    case .failure(let error):
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }

    func updateTodo(todo: TodoModel, title: String, description: String?, completed: Bool) {
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.updateTodo(id: todo.id, title: title, description: description, completed: completed) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.fetchTodos(query: nil)
                    case .failure(let error):
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }

    func deleteTodo(todo: TodoModel) {
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.deleteTodo(id: todo.id) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.fetchTodos(query: nil)
                    case .failure(let error):
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }

    func toggleCompleted(todo: TodoModel) {
        queue.addOperation { [weak self] in
            guard let self = self else { return }
            self.storage.toggleCompleted(id: todo.id) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        self.fetchTodos(query: nil)
                    case .failure(let error):
                        self.output?.didFail(error: error)
                    }
                }
            }
        }
    }
}
