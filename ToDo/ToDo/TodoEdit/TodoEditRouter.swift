import UIKit

final class TodoEditRouter: TodoEditRouterProtocol {
    static func createModule(mode: TodoEditMode, output: TodoEditModuleOutput?) -> UIViewController {
        let view = TodoEditViewController()
        let presenter = TodoEditPresenter(mode: mode)
        let interactor = TodoEditInteractor()
        let router = TodoEditRouter()

        view.presenter = presenter

        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        presenter.moduleOutput = output

        interactor.output = presenter

        let nav = UINavigationController(rootViewController: view)
        return nav
    }

    func close(from view: UIViewController) {
        if let nav = view.navigationController, nav.viewControllers.first != view {
            nav.popViewController(animated: true)
        } else {
            view.dismiss(animated: true)
        }
    }
}
