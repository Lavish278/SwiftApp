// SettingsViewController.swift
// ProfileManagerApp
// Tab 2 – App settings with info, theme toggle, and about section

import UIKit

class SettingsViewController: UIViewController {

    // MARK: - Data

    private enum SettingItem {
        case toggle(title: String, subtitle: String, icon: String, color: UIColor, isOn: Bool)
        case info(title: String, value: String, icon: String, color: UIColor)
        case action(title: String, subtitle: String, icon: String, color: UIColor)
    }

    private var sections: [[SettingItem]] = []

    // MARK: - UI Elements

    private var tableView: UITableView!
    private var headerView: UIView!
    private var isDarkMode = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        buildData()
        setupNavigationBar()
        setupUI()
    }

    // MARK: - Setup

    private func buildData() {
        sections = [
            // Section 0 — Appearance
            [
                .toggle(title: "Dark Mode", subtitle: "Switch app theme",
                        icon: "moon.stars.fill", color: UIColor(hex: "#7C3AED"), isOn: isDarkMode),
            ],
            // Section 1 — App Info
            [
                .info(title: "Version",     value: "1.0.0",            icon: "app.badge",         color: UIColor(hex: "#2563EB")),
                .info(title: "Developer",   value: "Profile Manager",   icon: "person.crop.circle", color: UIColor(hex: "#059669")),
                .info(title: "Framework",   value: "UIKit + Swift",     icon: "swift",              color: UIColor(hex: "#F97316")),
                .info(title: "Platform",    value: "iOS 16+",           icon: "iphone",             color: UIColor(hex: "#6366F1")),
            ],
            // Section 2 — Actions
            [
                .action(title: "Privacy Policy", subtitle: "Read how we protect your data",
                        icon: "lock.shield.fill", color: UIColor(hex: "#10B981")),
                .action(title: "Rate the App",   subtitle: "Leave a review on the App Store",
                        icon: "star.fill",        color: UIColor(hex: "#F59E0B")),
                .action(title: "Send Feedback",  subtitle: "Help us improve",
                        icon: "envelope.fill",    color: UIColor(hex: "#EF4444")),
            ],
        ]
    }

    private func setupNavigationBar() {
        title = "Settings"
        navigationController?.navigationBar.prefersLargeTitles = true

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppTheme.Colors.gradientStart
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: AppTheme.Fonts.subtitle(size: 18)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: AppTheme.Fonts.title(size: 34)
        ]
        navigationController?.navigationBar.standardAppearance   = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor            = .white
    }

    private func setupUI() {
        view.backgroundColor = AppTheme.Colors.background

        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor  = .clear
        tableView.separatorColor   = AppTheme.Colors.separator
        tableView.delegate         = self
        tableView.dataSource       = self
        tableView.register(SettingsCell.self, forCellReuseIdentifier: SettingsCell.reuseID)
        tableView.rowHeight        = 60

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        // Footer with app signature
        let footer = buildFooter()
        tableView.tableFooterView = footer
    }

    private func buildFooter() -> UIView {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 100))

        let label = UILabel()
        label.text          = "Profile Manager App\nMade with ❤️ in Swift"
        label.font          = AppTheme.Fonts.caption(size: 12)
        label.textColor     = AppTheme.Colors.secondaryText
        label.textAlignment = .center
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
        return container
    }
}

// MARK: - UITableViewDataSource

extension SettingsViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SettingsCell.reuseID, for: indexPath) as! SettingsCell
        cell.configure(with: sections[indexPath.section][indexPath.row])

        // Toggle callback
        cell.onToggle = { [weak self] isOn in
            self?.isDarkMode = isOn
            self?.applyTheme(dark: isOn)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        ["Appearance", "About", "More"][section]
    }
}

// MARK: - UITableViewDelegate

extension SettingsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let item = sections[indexPath.section][indexPath.row]
        if case .action(let title, _, _, _) = item {
            let alert = UIAlertController(title: title, message: "This feature is coming soon!", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

// MARK: - Theme Toggle

extension SettingsViewController {
    private func applyTheme(dark: Bool) {
        // In a production app you'd drive this through a ThemeManager
        // For this demo, we just show a toast
        let banner = UILabel()
        banner.text            = dark ? "🌙 Dark Mode On" : "☀️ Light Mode On"
        banner.textAlignment   = .center
        banner.font            = AppTheme.Fonts.subtitle(size: 14)
        banner.textColor       = .white
        banner.backgroundColor = dark ? UIColor(hex: "#1E1B4B") : AppTheme.Colors.gradientStart
        banner.layer.cornerRadius = 12
        banner.clipsToBounds   = true
        banner.translatesAutoresizingMaskIntoConstraints = false
        banner.alpha           = 0

        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            banner.widthAnchor.constraint(equalToConstant: 200),
            banner.heightAnchor.constraint(equalToConstant: 44),
        ])

        UIView.animate(withDuration: 0.3, animations: { banner.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, animations: { banner.alpha = 0 }) { _ in
                banner.removeFromSuperview()
            }
        }
    }
}

// MARK: - SettingsCell

class SettingsCell: UITableViewCell {

    static let reuseID = "SettingsCell"
    var onToggle: ((Bool) -> Void)?

    private let iconContainer: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        v.widthAnchor.constraint(equalToConstant: 36).isActive = true
        v.heightAnchor.constraint(equalToConstant: 36).isActive = true
        return v
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor        = .white
        iv.contentMode      = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font      = AppTheme.Fonts.subtitle(size: 15)
        l.textColor = AppTheme.Colors.primaryText
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.font      = AppTheme.Fonts.body(size: 12)
        l.textColor = AppTheme.Colors.secondaryText
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let valueLabel: UILabel = {
        let l = UILabel()
        l.font      = AppTheme.Fonts.body(size: 14)
        l.textColor = AppTheme.Colors.secondaryText
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let toggle: UISwitch = {
        let s = UISwitch()
        s.onTintColor = AppTheme.Colors.gradientStart
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = AppTheme.Colors.cardBackground
        selectionStyle  = .default

        iconContainer.addSubview(iconImageView)
        contentView.addSubview(iconContainer)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(toggle)

        toggle.addTarget(self, action: #selector(toggleChanged), for: .valueChanged)

        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            subtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12),

            valueLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            valueLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            toggle.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            toggle.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
        ])
    }

    func configure(with item: SettingItem) {
        toggle.isHidden    = true
        valueLabel.isHidden = true

        switch item {
        case .toggle(let title, let subtitle, let icon, let color, let isOn):
            titleLabel.text    = title
            subtitleLabel.text = subtitle
            iconImageView.image = UIImage(systemName: icon)
            iconContainer.backgroundColor = color
            toggle.isOn        = isOn
            toggle.isHidden    = false
            accessoryType      = .none

        case .info(let title, let value, let icon, let color):
            titleLabel.text     = title
            subtitleLabel.text  = nil
            valueLabel.text     = value
            iconImageView.image = UIImage(systemName: icon)
            iconContainer.backgroundColor = color
            valueLabel.isHidden = false
            accessoryType       = .none
            selectionStyle      = .none

        case .action(let title, let subtitle, let icon, let color):
            titleLabel.text     = title
            subtitleLabel.text  = subtitle
            iconImageView.image = UIImage(systemName: icon)
            iconContainer.backgroundColor = color
            accessoryType       = .disclosureIndicator
        }
    }

    @objc private func toggleChanged() {
        onToggle?(toggle.isOn)
    }
}
