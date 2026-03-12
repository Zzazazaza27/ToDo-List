import UIKit

final class TodoEditViewController: UIViewController, TodoEditViewProtocol {
    var presenter: TodoEditPresenterProtocol?

    private let titleField = UITextField()
    private let descriptionView = UITextView()
    private let activity = UIActivityIndicatorView(style: .medium)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Назад", style: .plain, target: self, action: #selector(didTapClose))
        navigationItem.leftBarButtonItem?.tintColor = .systemYellow

        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Сохранить", style: .done, target: self, action: #selector(didTapSave))
        navigationItem.rightBarButtonItem?.tintColor = .systemYellow

        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.placeholder = "Название"
        titleField.textColor = .white
        titleField.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        titleField.layer.cornerRadius = 10
        titleField.setLeftPadding(12)
        titleField.addTarget(self, action: #selector(titleChanged), for: .editingChanged)

        descriptionView.translatesAutoresizingMaskIntoConstraints = false
        descriptionView.textColor = UIColor.white.withAlphaComponent(0.85)
        descriptionView.backgroundColor = UIColor.white.withAlphaComponent(0.06)
        descriptionView.layer.cornerRadius = 10
        descriptionView.font = .systemFont(ofSize: 15)
        descriptionView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        descriptionView.delegate = self

        activity.translatesAutoresizingMaskIntoConstraints = false
        activity.hidesWhenStopped = true
        activity.color = .white

        view.addSubview(titleField)
        view.addSubview(descriptionView)
        view.addSubview(activity)

        NSLayoutConstraint.activate([
            titleField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleField.heightAnchor.constraint(equalToConstant: 44),

            descriptionView.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 12),
            descriptionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            descriptionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            descriptionView.heightAnchor.constraint(greaterThanOrEqualToConstant: 180),

            activity.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activity.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        presenter?.viewDidLoad()
    }

    @objc private func didTapClose() {
        dismiss(animated: true)
    }

    @objc private func didTapSave() {
        presenter?.didTapSave()
    }

    @objc private func titleChanged() {
        presenter?.didChangeTitle(titleField.text ?? "")
    }

    func setTitle(_ text: String) {
        titleField.text = text
    }

    func setDescription(_ text: String?) {
        descriptionView.text = text ?? ""
    }

    func setNavigationTitle(_ text: String) {
        title = text
    }

    func setSaveEnabled(_ enabled: Bool) {
        navigationItem.rightBarButtonItem?.isEnabled = enabled
    }

    func setLoading(_ loading: Bool) {
        if loading { activity.startAnimating() } else { activity.stopAnimating() }
        view.isUserInteractionEnabled = !loading
    }

    func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension TodoEditViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        presenter?.didChangeDescription(textView.text)
    }
}

private extension UITextField {
    func setLeftPadding(_ value: CGFloat) {
        let v = UIView(frame: CGRect(x: 0, y: 0, width: value, height: 1))
        leftView = v
        leftViewMode = .always
    }
}
