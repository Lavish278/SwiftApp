// ProfileDetailViewController.swift
// ProfileManagerApp
// Shows full profile details with hero header, name, bio, and edit button

import UIKit

class ProfileDetailViewController: UIViewController {

    // MARK: - Properties
    var profile: Profile!
    var onProfileUpdated: ((Profile) -> Void)?

    // MARK: - UI Elements

    private let scrollView: UIScrollView = {
        let s = UIScrollView()
        s.translatesAutoresizingMaskIntoConstraints = false
        s.showsVerticalScrollIndicator = false
        return s
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // Hero header with gradient background
    private let heroView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.clipsToBounds = true
        return v
    }()

    // Large avatar
    private let avatarContainer: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = .white
        return v
    }()

    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode   = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let avatarInitialLabel: UILabel = {
        let l = UILabel()
        l.font          = AppTheme.Fonts.title(size: 48)
        l.textColor     = .white
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.font          = AppTheme.Fonts.title(size: 28)
        l.textColor     = AppTheme.Colors.primaryText
        l.textAlignment = .center
        l.numberOfLines = 2
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let badgeLabel: UILabel = {
        let l = UILabel()
        l.text          = "Profile"
        l.font          = AppTheme.Fonts.caption(size: 11)
        l.textColor     = AppTheme.Colors.gradientStart
        l.backgroundColor = AppTheme.Colors.gradientStart.withAlphaComponent(0.12)
        l.textAlignment = .center
        l.layer.cornerRadius = 8
        l.clipsToBounds = true
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let bioCardView: UIView = {
        let v = UIView()
        v.backgroundColor   = AppTheme.Colors.cardBackground
        v.layer.cornerRadius = 20
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let bioHeaderLabel: UILabel = {
        let l = UILabel()
        l.text      = "About"
        l.font      = AppTheme.Fonts.subtitle(size: 13)
        l.textColor = AppTheme.Colors.secondaryText
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let bioLabel: UILabel = {
        let l = UILabel()
        l.font          = AppTheme.Fonts.body(size: 16)
        l.textColor     = AppTheme.Colors.primaryText
        l.numberOfLines = 0
        l.lineBreakMode = .byWordWrapping
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let statsCardView: UIView = {
        let v = UIView()
        v.backgroundColor   = AppTheme.Colors.cardBackground
        v.layer.cornerRadius = 20
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let editButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Edit Profile", for: .normal)
        b.titleLabel?.font  = AppTheme.Fonts.subtitle(size: 17)
        b.layer.cornerRadius = 16
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupUI()
        populateData()
        setupAnimations()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        heroView.addGradientBackground()
        avatarContainer.layer.cornerRadius = AppTheme.Dimensions.avatarLarge / 2 + 4
        avatarImageView.layer.cornerRadius  = AppTheme.Dimensions.avatarLarge / 2
        editButton.applyGradient()
    }

    // MARK: - Setup

    private func setupNavigationBar() {
        title = "Profile"
        navigationController?.navigationBar.tintColor = .white

        let editBarButton = UIBarButtonItem(
            image: UIImage(systemName: "pencil.circle"),
            style: .plain,
            target: self,
            action: #selector(editTapped)
        )
        navigationItem.rightBarButtonItem = editBarButton
    }

    private func setupUI() {
        view.backgroundColor = AppTheme.Colors.background

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(heroView)
        heroView.addSubview(avatarContainer)
        avatarContainer.addSubview(avatarImageView)
        avatarImageView.addSubview(avatarInitialLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(badgeLabel)
        contentView.addSubview(bioCardView)
        bioCardView.addSubview(bioHeaderLabel)
        bioCardView.addSubview(bioLabel)
        contentView.addSubview(statsCardView)
        contentView.addSubview(editButton)

        AppTheme.applyShadow(to: avatarContainer, opacity: 0.2, radius: 16, offset: CGSize(width: 0, height: 8))
        AppTheme.applyShadow(to: bioCardView,     opacity: 0.08, radius: 12)
        AppTheme.applyShadow(to: statsCardView,   opacity: 0.08, radius: 12)
        AppTheme.applyShadow(to: editButton,      opacity: 0.25, radius: 12, offset: CGSize(width: 0, height: 6))

        buildStatsCard()
        editButton.addTarget(self, action: #selector(editTapped), for: .touchUpInside)

        let avatarSize = AppTheme.Dimensions.avatarLarge
        let heroHeight: CGFloat = 220

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            // Hero
            heroView.topAnchor.constraint(equalTo: contentView.topAnchor),
            heroView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            heroView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            heroView.heightAnchor.constraint(equalToConstant: heroHeight),

            // Avatar container (overlapping hero)
            avatarContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarContainer.centerYAnchor.constraint(equalTo: heroView.bottomAnchor),
            avatarContainer.widthAnchor.constraint(equalToConstant: avatarSize + 8),
            avatarContainer.heightAnchor.constraint(equalToConstant: avatarSize + 8),

            // Avatar image inside container
            avatarImageView.centerXAnchor.constraint(equalTo: avatarContainer.centerXAnchor),
            avatarImageView.centerYAnchor.constraint(equalTo: avatarContainer.centerYAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: avatarSize),
            avatarImageView.heightAnchor.constraint(equalToConstant: avatarSize),

            // Initial label inside avatar
            avatarInitialLabel.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            avatarInitialLabel.centerYAnchor.constraint(equalTo: avatarImageView.centerYAnchor),

            // Name
            nameLabel.topAnchor.constraint(equalTo: avatarContainer.bottomAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            // Badge
            badgeLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            badgeLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 70),
            badgeLabel.heightAnchor.constraint(equalToConstant: 24),

            // Bio card
            bioCardView.topAnchor.constraint(equalTo: badgeLabel.bottomAnchor, constant: 24),
            bioCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            bioCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            bioHeaderLabel.topAnchor.constraint(equalTo: bioCardView.topAnchor, constant: 16),
            bioHeaderLabel.leadingAnchor.constraint(equalTo: bioCardView.leadingAnchor, constant: 20),
            bioHeaderLabel.trailingAnchor.constraint(equalTo: bioCardView.trailingAnchor, constant: -20),

            bioLabel.topAnchor.constraint(equalTo: bioHeaderLabel.bottomAnchor, constant: 8),
            bioLabel.leadingAnchor.constraint(equalTo: bioCardView.leadingAnchor, constant: 20),
            bioLabel.trailingAnchor.constraint(equalTo: bioCardView.trailingAnchor, constant: -20),
            bioLabel.bottomAnchor.constraint(equalTo: bioCardView.bottomAnchor, constant: -20),

            // Stats card
            statsCardView.topAnchor.constraint(equalTo: bioCardView.bottomAnchor, constant: 16),
            statsCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            statsCardView.heightAnchor.constraint(equalToConstant: 80),

            // Edit button
            editButton.topAnchor.constraint(equalTo: statsCardView.bottomAnchor, constant: 32),
            editButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            editButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            editButton.heightAnchor.constraint(equalToConstant: 54),
            editButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
        ])
    }

    private func buildStatsCard() {
        let stats: [(String, String)] = [
            ("📝", "Bio"),
            ("✅", "Active"),
            ("⭐️", "Member"),
        ]
        let stack = UIStackView()
        stack.axis         = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false

        stats.forEach { emoji, label in
            let col = UIStackView()
            col.axis      = .vertical
            col.alignment = .center
            col.spacing   = 4

            let emojiLabel    = UILabel()
            emojiLabel.text   = emoji
            emojiLabel.font   = UIFont.systemFont(ofSize: 24)

            let textLabel     = UILabel()
            textLabel.text    = label
            textLabel.font    = AppTheme.Fonts.caption(size: 11)
            textLabel.textColor = AppTheme.Colors.secondaryText

            col.addArrangedSubview(emojiLabel)
            col.addArrangedSubview(textLabel)
            stack.addArrangedSubview(col)
        }

        statsCardView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: statsCardView.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: statsCardView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: statsCardView.trailingAnchor),
        ])
    }

    // MARK: - Populate

    private func populateData() {
        nameLabel.text = profile.name
        bioLabel.text  = profile.bio

        if let img = profile.image {
            avatarImageView.image       = img
            avatarInitialLabel.text     = nil
            avatarImageView.backgroundColor = .clear
        } else {
            avatarImageView.image       = nil
            avatarInitialLabel.text     = String(profile.name.prefix(1)).uppercased()
            avatarImageView.backgroundColor = avatarColor(for: profile.name)
        }

        badgeLabel.text = "  \(profile.name.components(separatedBy: " ").first ?? "User")  "
    }

    private func avatarColor(for name: String) -> UIColor {
        let colors: [UIColor] = [
            UIColor(hex: "#4F46E5"), UIColor(hex: "#7C3AED"),
            UIColor(hex: "#2563EB"), UIColor(hex: "#059669"),
            UIColor(hex: "#DC2626"), UIColor(hex: "#D97706"),
        ]
        return colors[abs(name.hashValue) % colors.count]
    }

    // MARK: - Animations

    private func setupAnimations() {
        // Fade-in on appear
        contentView.alpha     = 0
        contentView.transform = CGAffineTransform(translationX: 0, y: 20)
        UIView.animate(withDuration: 0.5, delay: 0.1, usingSpringWithDamping: 0.85,
                       initialSpringVelocity: 0, options: .curveEaseOut) {
            self.contentView.alpha     = 1
            self.contentView.transform = .identity
        }
    }

    // MARK: - Actions

    @objc private func editTapped() {
        editButton.animateTap()
        let vc   = AddEditProfileViewController()
        vc.mode  = .edit(profile)
        vc.onSave = { [weak self] updated in
            guard let self = self else { return }
            self.profile = updated
            self.populateData()
            self.onProfileUpdated?(updated)
        }
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
    }
}
