import Foundation
import UIKit

final class TodoEditPresenter: TodoEditPresenterProtocol {
    weak var view: TodoEditViewProtocol?
    var interactor: TodoEditInteractorProtocol?
    var router: TodoEditRouterProtocol?
    weak var moduleOutput: TodoEditModuleOutput?

    private let mode: TodoEditMode

    private var titleText: String = ""
    private var descriptionText: String = ""
    private var completed: Bool = false

    init(mode: TodoEditMode) {
        self.mode = mode
    }

    func viewDidLoad() {
        switch mode {
        case .create:
            view?.setNavigationTitle("Новая задача")
            view?.setTitle("")
            view?.setDescription(nil)
            titleText = ""
            descriptionText = ""
            completed = false
        case .edit(let todo):
            view?.setNavigationTitle("Редактировать")
            view?.setTitle(todo.title)
            view?.setDescription(todo.description)
            titleText = todo.title
            descriptionText = todo.description ?? ""
            completed = todo.completed
        }
        view?.setSaveEnabled(!titleText.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty)
    }

    func didChangeTitle(_ text: String) {
        titleText = text
        view?.setSaveEnabled(!titleText.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty)
    }

    func didChangeDescription(_ text: String) {
        descriptionText = text
    }

    func didTapSave() {
        let trimmed = titleText.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        switch mode {
        case .create:
            interactor?.create(title: trimmed, description: descriptionText.isEmpty ? nil : descriptionText)
        case .edit(let todo):
            interactor?.update(id: todo.id, title: trimmed, description: descriptionText.isEmpty ? nil : descriptionText, completed: completed)
        }
    }
}

extension TodoEditPresenter: TodoEditInteractorOutputProtocol {
    func didSave() {
        moduleOutput?.todoEditDidFinish()
        if let vc = view as? UIViewController {
            router?.close(from: vc)
        }
    }

    func didFail(_ error: Error) {
        view?.showError(error.localizedDescription)
    }

    func didSetLoading(_ loading: Bool) {
        view?.setLoading(loading)
    }
}
