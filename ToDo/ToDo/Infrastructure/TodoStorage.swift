import CoreData
import Foundation

protocol TodoStorageProtocol {
    func fetchTodos(query: String?, completion: @escaping (Result<[TodoModel], Error>) -> Void)
    func createTodo(title: String, description: String?, completion: @escaping (Result<Void, Error>) -> Void)
    func updateTodo(id: Int64, title: String, description: String?, completed: Bool, completion: @escaping (Result<Void, Error>) -> Void)
    func deleteTodo(id: Int64, completion: @escaping (Result<Void, Error>) -> Void)
    func toggleCompleted(id: Int64, completion: @escaping (Result<Void, Error>) -> Void)
    func upsertRemoteTodos(_ remote: [DummyJSONClient.Todo], completion: @escaping (Result<Void, Error>) -> Void)
}

final class TodoStorage: TodoStorageProtocol {
    private let container: NSPersistentContainer

    init(container: NSPersistentContainer = PersistenceController.shared.container) {
        self.container = container
    }

    func fetchTodos(query: String?, completion: @escaping (Result<[TodoModel], Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                let request = NSFetchRequest<TodoEntity>(entityName: "TodoEntity")
                request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
                if let query = query, !query.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty {
                    let q = query.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
                    request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                        NSPredicate(format: "title CONTAINS[cd] %@", q),
                        NSPredicate(format: "todoDescription CONTAINS[cd] %@", q)
                    ])
                }

                let entities = try context.fetch(request)
                let models = entities.map { e in
                    TodoModel(
                        id: e.id,
                        title: e.title ?? "",
                        description: e.todoDescription,
                        createdAt: e.createdAt ?? Date(),
                        completed: e.completed
                    )
                }
                completion(.success(models))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func createTodo(title: String, description: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                let entity = TodoEntity(context: context)
                entity.id = self.nextId(in: context)
                entity.title = title
                entity.todoDescription = description
                entity.createdAt = Date()
                entity.completed = false
                try context.save()
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func updateTodo(id: Int64, title: String, description: String?, completed: Bool, completion: @escaping (Result<Void, Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                if let entity = try self.fetchEntity(id: id, in: context) {
                    entity.title = title
                    entity.todoDescription = description
                    entity.completed = completed
                    try context.save()
                }
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func deleteTodo(id: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                if let entity = try self.fetchEntity(id: id, in: context) {
                    context.delete(entity)
                    try context.save()
                }
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func toggleCompleted(id: Int64, completion: @escaping (Result<Void, Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                if let entity = try self.fetchEntity(id: id, in: context) {
                    entity.completed.toggle()
                    try context.save()
                }
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func upsertRemoteTodos(_ remote: [DummyJSONClient.Todo], completion: @escaping (Result<Void, Error>) -> Void) {
        container.performBackgroundTask { context in
            do {
                for r in remote {
                    let entity = try self.fetchEntity(id: r.id, in: context) ?? TodoEntity(context: context)
                    entity.id = r.id
                    entity.title = r.todo
                    if entity.createdAt == nil {
                        entity.createdAt = Date()
                    }
                    entity.completed = r.completed
                }
                if context.hasChanges {
                    try context.save()
                }
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    private func fetchEntity(id: Int64, in context: NSManagedObjectContext) throws -> TodoEntity? {
        let request = NSFetchRequest<TodoEntity>(entityName: "TodoEntity")
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %lld", id)
        return try context.fetch(request).first
    }

    private func nextId(in context: NSManagedObjectContext) -> Int64 {
        let request = NSFetchRequest<NSDictionary>(entityName: "TodoEntity")
        request.resultType = .dictionaryResultType
        let expr = NSExpressionDescription()
        expr.name = "maxId"
        expr.expression = NSExpression(forFunction: "max:", arguments: [NSExpression(forKeyPath: "id")])
        expr.expressionResultType = .integer64AttributeType
        request.propertiesToFetch = [expr]

        do {
            let result = try context.fetch(request)
            let maxId = (result.first?["maxId"] as? Int64) ?? 0
            return maxId + 1
        } catch {
            return Int64(Date().timeIntervalSince1970)
        }
    }
}
