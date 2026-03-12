import Foundation
import UIKit

protocol TodoDetailViewProtocol: AnyObject {
    func show(todo: TodoModel)
}

protocol TodoDetailPresenterProtocol: AnyObject {
    func viewDidLoad()
}

protocol TodoDetailRouterProtocol: AnyObject {
    static func createModule(todo: TodoModel) -> UIViewController
}
