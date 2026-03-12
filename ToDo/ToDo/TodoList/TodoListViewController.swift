import UIKit

final class TodoListViewController: UIViewController, TodoListViewProtocol {
    var presenter: TodoListPresenterProtocol?

    private var todos: [TodoModel] = []

    private var contextMenuIndexPath: IndexPath?

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let activity = UIActivityIndicatorView(style: .medium)
    private let searchController = UISearchController(searchResultsController: nil)
    private let bottomBar = TodoListBottomBar()

    private lazy var dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yy"
        return f
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        title = "Задачи"
        view.backgroundColor = .black

        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .black
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .systemYellow

        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.searchBarStyle = .minimal
        searchController.searchBar.placeholder = "Search"
        searchController.searchBar.tintColor = .systemYellow
        searchController.searchBar.searchTextField.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        searchController.searchBar.searchTextField.textColor = .white
        if let leftView = searchController.searchBar.searchTextField.leftView as? UIImageView {
            leftView.tintColor = .white.withAlphaComponent(0.5)
        }
        
        let placeholderAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.white.withAlphaComponent(0.5)]
        searchController.searchBar.searchTextField.attributedPlaceholder = NSAttributedString(string: "Search", attributes: placeholderAttributes)
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TodoCell.self, forCellReuseIdentifier: TodoCell.reuseId)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72
        tableView.separatorStyle = .singleLine
        tableView.separatorColor = UIColor.white.withAlphaComponent(0.08)
        tableView.backgroundColor = .clear
        tableView.tableFooterView = UIView()

        activity.translatesAutoresizingMaskIntoConstraints = false
        activity.hidesWhenStopped = true
        activity.color = .white

        bottomBar.countLabel.text = "0 задач"
        bottomBar.addButton.addTarget(self, action: #selector(didTapAdd), for: .touchUpInside)

        view.addSubview(tableView)
        view.addSubview(activity)
        view.addSubview(bottomBar)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),

            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activity.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activity.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        presenter?.viewDidLoad()
    }

    func showTodos(_ todos: [TodoModel]) {
        self.todos = todos
        bottomBar.countLabel.text = "\(todos.count) задач"
        tableView.reloadData()
    }

    func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func setLoading(_ isLoading: Bool) {
        if isLoading {
            activity.startAnimating()
        } else {
            activity.stopAnimating()
        }
    }

    @objc private func didTapAdd() {
        let vc = TodoEditRouter.createModule(mode: .create, output: self)
        present(vc, animated: true)
    }
}

extension TodoListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        todos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let todo = todos[indexPath.row]
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TodoCell.reuseId, for: indexPath) as? TodoCell else {
            return UITableViewCell()
        }

        let dateText = dateFormatter.string(from: todo.createdAt)
        cell.configure(with: todo, dateText: dateText)
        
        cell.onStatusToggle = { [weak self] in
            self?.presenter?.didToggleCompleted(todo: todo)
        }
        return cell
    }
}

extension TodoListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter?.didSelectTodo(todos[indexPath.row])
    }

    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let todo = todos[indexPath.row]
        contextMenuIndexPath = indexPath
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            guard let self = self else { return UIMenu() }

            let edit = UIAction(title: "Редактировать", image: UIImage(systemName: "pencil")) { [weak self] _ in
                guard let self = self else { return }
                let vc = TodoEditRouter.createModule(mode: .edit(todo), output: self)
                self.present(vc, animated: true)
            }

            let share = UIAction(title: "Поделиться", image: UIImage(systemName: "square.and.arrow.up")) { [weak self] _ in
                self?.presenter?.didRequestShare(todo: todo)
            }

            let delete = UIAction(title: "Удалить", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                self?.presenter?.didRequestDelete(todo: todo)
            }

            return UIMenu(title: "", children: [edit, share, delete])
        }
    }

    func tableView(_ tableView: UITableView, previewForHighlightingContextMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? {
        makeContextMenuPreview(for: tableView)
    }

    func tableView(_ tableView: UITableView, previewForDismissingContextMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? {
        makeContextMenuPreview(for: tableView)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let todo = todos[indexPath.row]

        let delete = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, completion in
            self?.presenter?.didRequestDelete(todo: todo)
            completion(true)
        }

        let toggle = UIContextualAction(style: .normal, title: todo.completed ? "Не выполн." : "Выполн.") { [weak self] _, _, completion in
            self?.presenter?.didToggleCompleted(todo: todo)
            completion(true)
        }
        toggle.backgroundColor = .systemGreen

        return UISwipeActionsConfiguration(actions: [delete, toggle])
    }

    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let todo = todos[indexPath.row]

        let more = UIContextualAction(style: .normal, title: "Еще") { [weak self] _, _, completion in
            self?.presentActions(todo: todo)
            completion(true)
        }
        more.backgroundColor = UIColor.white.withAlphaComponent(0.12)

        return UISwipeActionsConfiguration(actions: [more])
    }
}

private extension TodoListViewController {
    func presentActions(todo: TodoModel) {
        let sheet = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

        sheet.addAction(UIAlertAction(title: "Редактировать", style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            let vc = TodoEditRouter.createModule(mode: .edit(todo), output: self)
            self.present(vc, animated: true)
        }))

        sheet.addAction(UIAlertAction(title: "Поделиться", style: .default, handler: { [weak self] _ in
            self?.presenter?.didRequestShare(todo: todo)
        }))

        sheet.addAction(UIAlertAction(title: "Удалить", style: .destructive, handler: { [weak self] _ in
            self?.presenter?.didRequestDelete(todo: todo)
        }))

        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))

        if let popover = sheet.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.maxY - 44, width: 1, height: 1)
        }

        present(sheet, animated: true)
    }
}

private extension TodoListViewController {
    func makeContextMenuPreview(for tableView: UITableView) -> UITargetedPreview? {
        guard let indexPath = contextMenuIndexPath else { return nil }
        guard let cell = tableView.cellForRow(at: indexPath) else { return nil }

        let params = UIPreviewParameters()
        params.backgroundColor = .clear

        let target = UIPreviewTarget(container: tableView, center: cell.center)
        return UITargetedPreview(view: cell.contentView, parameters: params, target: target)
    }
}

extension TodoListViewController: TodoEditModuleOutput {
    func todoEditDidFinish() {
        presenter?.didUpdateSearchText(searchController.searchBar.text ?? "")
    }
}

extension TodoListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        presenter?.didUpdateSearchText(searchController.searchBar.text ?? "")
    }
}
