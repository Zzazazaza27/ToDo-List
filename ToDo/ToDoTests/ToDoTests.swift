//
//  ToDoTests.swift
//  ToDoTests
//
//  Created by Zaza on 12.03.2026.
//

import XCTest
import CoreData
@testable import ToDo

class ToDoTests: XCTestCase {

    private func makeInMemoryContainer() -> NSPersistentContainer {
        PersistenceController(inMemory: true).container
    }

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.

        let exp = expectation(description: "create+fetch")
        let storage = TodoStorage(container: makeInMemoryContainer())
        storage.createTodo(title: "A", description: "B") { result in
            switch result {
            case .success:
                storage.fetchTodos(query: nil) { fetchResult in
                    switch fetchResult {
                    case .success(let todos):
                        XCTAssertEqual(todos.count, 1)
                        XCTAssertEqual(todos.first?.title, "A")
                    case .failure(let error):
                        XCTFail("Fetch failed: \(error)")
                    }
                    exp.fulfill()
                }
            case .failure(let error):
                XCTFail("Create failed: \(error)")
                exp.fulfill()
            }
        }
        wait(for: [exp], timeout: 2.0)
    }

    func testTodoStorage_SearchByTitle() throws {
        let exp = expectation(description: "search")
        let storage = TodoStorage(container: makeInMemoryContainer())

        storage.createTodo(title: "Buy milk", description: nil) { (r1: Result<Void, Error>) in
            switch r1 {
            case .success:
                storage.createTodo(title: "Workout", description: nil) { (r2: Result<Void, Error>) in
                    switch r2 {
                    case .success:
                        storage.fetchTodos(query: "milk") { result in
                            switch result {
                            case .success(let todos):
                                XCTAssertEqual(todos.count, 1)
                                XCTAssertEqual(todos.first?.title, "Buy milk")
                            case .failure(let error):
                                XCTFail("Search failed: \(error)")
                            }
                            exp.fulfill()
                        }
                    case .failure(let error):
                        XCTFail("Create failed: \(error)")
                        exp.fulfill()
                    }
                }
            case .failure(let error):
                XCTFail("Create failed: \(error)")
                exp.fulfill()
            }
        }

        wait(for: [exp], timeout: 2.0)
    }

    func testTodoStorage_Delete() throws {
        let exp = expectation(description: "delete")
        let storage = TodoStorage(container: makeInMemoryContainer())

        storage.createTodo(title: "A", description: nil) { (r1: Result<Void, Error>) in
            switch r1 {
            case .success:
                storage.fetchTodos(query: nil) { fetchResult in
                switch fetchResult {
                case .success(let todos):
                    guard let todo = todos.first else {
                        XCTFail("No todo")
                        exp.fulfill()
                        return
                    }
                    storage.deleteTodo(id: todo.id) { deleteResult in
                        switch deleteResult {
                        case .success:
                            storage.fetchTodos(query: nil) { afterDelete in
                                switch afterDelete {
                                case .success(let remaining):
                                    XCTAssertEqual(remaining.count, 0)
                                case .failure(let error):
                                    XCTFail("Fetch failed: \(error)")
                                }
                                exp.fulfill()
                            }
                        case .failure(let error):
                            XCTFail("Delete failed: \(error)")
                            exp.fulfill()
                        }
                    }
                case .failure(let error):
                    XCTFail("Fetch failed: \(error)")
                    exp.fulfill()
                }
            }
            case .failure(let error):
                XCTFail("Create failed: \(error)")
                exp.fulfill()
            }
        }

        wait(for: [exp], timeout: 2.0)
    }

    func testPresenter_viewDidLoadTriggersInteractor() throws {
        final class InteractorMock: TodoListInteractorProtocol {
            var didLoadInitial = false
            var didFetch = false
            func loadInitialTodosIfNeeded() { didLoadInitial = true }
            func fetchTodos(query: String?) { didFetch = true }
            func createTodo(title: String, description: String?) {}
            func updateTodo(todo: TodoModel, title: String, description: String?, completed: Bool) {}
            func deleteTodo(todo: TodoModel) {}
            func toggleCompleted(todo: TodoModel) {}
        }

        final class ViewMock: TodoListViewProtocol {
            var loadingStates: [Bool] = []
            func showTodos(_ todos: [TodoModel]) {}
            func showError(_ message: String) {}
            func setLoading(_ isLoading: Bool) { loadingStates.append(isLoading) }
        }

        let presenter = TodoListPresenter()
        let interactor = InteractorMock()
        let view = ViewMock()

        presenter.interactor = interactor
        presenter.view = view

        presenter.viewDidLoad()

        XCTAssertTrue(interactor.didLoadInitial)
        XCTAssertTrue(interactor.didFetch)
        XCTAssertEqual(view.loadingStates.first, true)
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}
