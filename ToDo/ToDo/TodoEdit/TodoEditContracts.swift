import Foundation
import UIKit

enum TodoEditMode {
    case create
    case edit(TodoModel)
}

protocol TodoEditViewProtocol: AnyObject {
    func setTitle(_ text: String)
    func setDescription(_ text: String?)
    func setNavigationTitle(_ text: String)
    func setSaveEnabled(_ enabled: Bool)
    func setLoading(_ loading: Bool)
    func showError(_ message: String)
}

protocol TodoEditPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didChangeTitle(_ text: String)
    func didChangeDescription(_ text: String)
    func didTapSave()
}

protocol TodoEditInteractorProtocol: AnyObject {
    func create(title: String, description: String?)
    func update(id: Int64, title: String, description: String?, completed: Bool)
}

protocol TodoEditInteractorOutputProtocol: AnyObject {
    func didSave()
    func didFail(_ error: Error)
    func didSetLoading(_ loading: Bool)
}

protocol TodoEditRouterProtocol: AnyObject {
    static func createModule(mode: TodoEditMode, output: TodoEditModuleOutput?) -> UIViewController
    func close(from view: UIViewController)
}

protocol TodoEditModuleOutput: AnyObject {
    func todoEditDidFinish()
}
