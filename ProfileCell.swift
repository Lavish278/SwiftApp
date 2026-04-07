// ProfileCell.swift
// ProfileManagerApp
// Custom UITableViewCell for displaying a profile in the list

import UIKit

class ProfileCell: UITableViewCell {

    static let reuseID = "ProfileCell"

    // MARK: - UI Elements (created programmatically — no Storyboard cell needed)

    private let cardView: UIView = {
        let v = UIView()
        v.backgroundColor   = AppTheme.Colors.cardBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode       = .scaleAspectFill
        iv.clipsToBounds     = true
        iv.layer.cornerRadius = AppTheme.Dimensions.avatarSmall / 2
        iv.translatesAutoresizingMaskIntoConstraints = false

        // Gradient placeholder
        iv.backgroundColor = AppTheme.Colors.gradientStart
        return iv
    }()

    private let avatarInitialLabel: UILabel = {
        let l = UILabel()
        l.textColor     = .white
        l.font          = AppTheme.Fonts.title(size: 20)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font      = AppTheme.Fonts.title(size: 17)
        l.textColor = AppTheme.Colors.primaryText
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let bioLabel: UILabel = {
        let l = UILabel()
        l.font          = AppTheme.Fonts.body(size: 13)
        l.textColor     = AppTheme.Colors.secondaryText
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let chevronImageView: UIImageView = {
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
        let iv = UIImageView(image: UIImage(systemName: "chevron.right", withConfiguration: config))
        iv.tintColor = AppTheme.Colors.accent
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let accentBar: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 2
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        backgroundColor    = .clear
        selectionStyle     = .none

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        avatarImageView.addSubview(avatarInitialLabel)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bioLabel)
        cardView.addSubview(chevronImageView)
        cardView.addSubview(accentBar)

        AppTheme.applyShadow(to: cardView, opacity: 0.10, radius: 10, offset: CGSize(width: 0, height: 4))

        NSLayoutConstraint.activate([
            // Card
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            // Accent bar (left edge)
            accentBar.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            accentBar.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            accentBar.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            accentBar.widthAnchor.constraint(equalToConstant: 4),

            // Avatar
            avatarImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            avatarImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: AppTheme.Dimensions.avatarSmall),
            avatarImageView.heightAnchor.constraint(equalToConstant: AppTheme.Dimensions.avatarSmall),

            // Initial label inside avatar
            avatarInitialLabel.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            avatarInitialLabel.centerYAnchor.constraint(equalTo: avatarImageView.centerYAnchor),

            // Chevron
            chevronImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            chevronImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 12),

            // Name
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -8),

            // Bio
            bioLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            bioLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            bioLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            bioLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -16),
        ])
    }

    // MARK: - Configure

    func configure(with profile: Profile) {
        nameLabel.text = profile.name
        bioLabel.text  = profile.bio

        // Avatar — use image or colored initial
        if let img = profile.image {
            avatarImageView.image    = img
            avatarInitialLabel.text  = nil
            avatarImageView.backgroundColor = .clear
        } else {
            avatarImageView.image    = nil
            avatarInitialLabel.text  = String(profile.name.prefix(1)).uppercased()
            avatarImageView.backgroundColor = avatarColor(for: profile.name)
        }

        // Accent bar gradient
        setAccentBarGradient()
    }

    private func setAccentBarGradient() {
        accentBar.layoutIfNeeded()
        let gradient = AppTheme.makeGradientLayer(frame: CGRect(x: 0, y: 0, width: 4, height: max(accentBar.bounds.height, 60)))
        gradient.cornerRadius = 2
        accentBar.layer.sublayers?.filter { $0 is CAGradientLayer }.forEach { $0.removeFromSuperlayer() }
        accentBar.layer.insertSublayer(gradient, at: 0)
    }

    // Deterministic color from name
    private func avatarColor(for name: String) -> UIColor {
        let colors: [UIColor] = [
            UIColor(hex: "#4F46E5"), UIColor(hex: "#7C3AED"),
            UIColor(hex: "#2563EB"), UIColor(hex: "#059669"),
            UIColor(hex: "#DC2626"), UIColor(hex: "#D97706"),
        ]
        let index = abs(name.hashValue) % colors.count
        return colors[index]
    }

    // MARK: - Highlight Animation

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: 0.15) {
            self.cardView.transform = highlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            self.cardView.alpha     = highlighted ? 0.85 : 1.0
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        setAccentBarGradient()
    }
}
