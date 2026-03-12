import UIKit

final class TodoCell: UITableViewCell {
    static let reuseId = "TodoCell"

    private let statusButton = UIButton(type: .custom)
    var onStatusToggle: (() -> Void)?
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let dateLabel = UILabel()
    private let vStack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        statusButton.translatesAutoresizingMaskIntoConstraints = false
        statusButton.tintColor = .systemGray3
        statusButton.addTarget(self, action: #selector(didTapStatus), for: .touchUpInside)

        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1

        descriptionLabel.font = .systemFont(ofSize: 13, weight: .regular)
        descriptionLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        descriptionLabel.numberOfLines = 2

        dateLabel.font = .systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = UIColor.white.withAlphaComponent(0.45)
        dateLabel.numberOfLines = 1

        vStack.axis = .vertical
        vStack.spacing = 4
        vStack.translatesAutoresizingMaskIntoConstraints = false
        vStack.addArrangedSubview(titleLabel)
        vStack.addArrangedSubview(descriptionLabel)
        vStack.addArrangedSubview(dateLabel)

        contentView.addSubview(statusButton)
        contentView.addSubview(vStack)

        NSLayoutConstraint.activate([
            statusButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            statusButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            statusButton.widthAnchor.constraint(equalToConstant: 24),
            statusButton.heightAnchor.constraint(equalToConstant: 24),

            vStack.leadingAnchor.constraint(equalTo: statusButton.trailingAnchor, constant: 12),
            vStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            vStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            vStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.attributedText = nil
        titleLabel.text = nil
        descriptionLabel.attributedText = nil
        descriptionLabel.isHidden = false
        statusButton.setImage(nil, for: .normal)
    }

    func configure(with todo: TodoModel, dateText: String) {
        // Сбрасываем всё перед настройкой
        titleLabel.attributedText = nil
        titleLabel.text = nil
        descriptionLabel.attributedText = nil
        descriptionLabel.text = nil
        
        if todo.completed {
            let symbolName = "checkmark.circle.fill"
            let image = UIImage(systemName: symbolName)
            statusButton.setImage(image, for: .normal)
            statusButton.tintColor = .systemYellow
            
            let titleAttr: [NSAttributedString.Key: Any] = [
                .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                .foregroundColor: UIColor.white.withAlphaComponent(0.5)
            ]
            titleLabel.attributedText = NSAttributedString(string: todo.title, attributes: titleAttr)
            
            if let desc = todo.description, !desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let descAttr: [NSAttributedString.Key: Any] = [
                    .foregroundColor: UIColor.white.withAlphaComponent(0.5)
                ]
                descriptionLabel.attributedText = NSAttributedString(string: desc, attributes: descAttr)
                descriptionLabel.isHidden = false
            } else {
                descriptionLabel.isHidden = true
            }
        } else {
            let symbolName = "circle"
            let image = UIImage(systemName: symbolName)
            statusButton.setImage(image, for: .normal)
            statusButton.tintColor = .white.withAlphaComponent(0.35)
            
            titleLabel.text = todo.title
            titleLabel.textColor = .white
            
            if let desc = todo.description, !desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                descriptionLabel.text = desc
                descriptionLabel.textColor = UIColor.white.withAlphaComponent(0.7)
                descriptionLabel.isHidden = false
            } else {
                descriptionLabel.isHidden = true
            }
        }
        
        dateLabel.text = dateText
    }

    @objc private func didTapStatus() {
        onStatusToggle?()
    }
}
