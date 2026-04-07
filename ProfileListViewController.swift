// ProfileListViewController.swift
// ProfileManagerApp
// Tab 1 – shows all profiles with a modern animated table view

import UIKit

class ProfileListViewController: UIViewController {

    // MARK: - Properties
    private let store = ProfileStore.shared
    private var tableView: UITableView!
    private var emptyStateView: UIView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupBackground()
        setupTableView()
        setupEmptyState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        updateEmptyState()
        animateCells()
    }

    // MARK: - UI Setup

    private func setupNavigationBar() {
        title = "Profiles"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        // Style nav bar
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

        // "+" Add button
        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus.circle.fill"),
            style: .plain,
            target: self,
            action: #selector(addProfileTapped)
        )
        addButton.tintColor = .white
        navigationItem.rightBarButtonItem = addButton
    }

    private func setupBackground() {
        view.backgroundColor = AppTheme.Colors.background
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor    = .clear
        tableView.separatorStyle     = .none
        tableView.rowHeight          = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        tableView.contentInset       = UIEdgeInsets(top: 8, left: 0, bottom: 24, right: 0)
        tableView.delegate           = self
        tableView.dataSource         = self
        tableView.register(ProfileCell.self, forCellReuseIdentifier: ProfileCell.reuseID)

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func setupEmptyState() {
        emptyStateView = UIView()
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.isHidden = true

        let iconLabel = UILabel()
        iconLabel.text          = "👤"
        iconLabel.font          = UIFont.systemFont(ofSize: 64)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text          = "No Profiles Yet"
        titleLabel.font          = AppTheme.Fonts.title(size: 22)
        titleLabel.textColor     = AppTheme.Colors.primaryText
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text          = "Tap + to create your first profile"
        subtitleLabel.font          = AppTheme.Fonts.body(size: 15)
        subtitleLabel.textColor     = AppTheme.Colors.secondaryText
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [iconLabel, titleLabel, subtitleLabel])
        stack.axis         = .vertical
        stack.spacing      = 12
        stack.alignment    = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        emptyStateView.addSubview(stack)
        view.addSubview(emptyStateView)

        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor),
            emptyStateView.widthAnchor.constraint(equalTo: view.widthAnchor),
            emptyStateView.heightAnchor.constraint(equalToConstant: 300),
        ])
    }

    // MARK: - State

    private func updateEmptyState() {
        let isEmpty            = store.profiles.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden      = isEmpty
    }

    // MARK: - Animations

    private func animateCells() {
        guard let cells = tableView.visibleCells as? [ProfileCell] else { return }
        cells.enumerated().forEach { index, cell in
            cell.alpha     = 0
            cell.transform = CGAffineTransform(translationX: 0, y: 30)
            UIView.animate(
                withDuration: 0.45,
                delay: Double(index) * 0.07,
                usingSpringWithDamping: 0.85,
                initialSpringVelocity: 0.5,
                options: .curveEaseOut,
                animations: {
                    cell.alpha     = 1
                    cell.transform = .identity
                }
            )
        }
    }

    // MARK: - Navigation

    @objc private func addProfileTapped() {
        let vc = AddEditProfileViewController()
        vc.mode            = .add
        vc.onSave          = { [weak self] profile in
            self?.store.addProfile(profile)
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
    }

    private func navigateToDetail(profile: Profile) {
        let vc = ProfileDetailViewController()
        vc.profile = profile
        vc.onProfileUpdated = { [weak self] updated in
            self?.store.updateProfile(updated)
            self?.tableView.reloadData()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ProfileListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.profiles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ProfileCell.reuseID, for: indexPath) as! ProfileCell
        cell.configure(with: store.profiles[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ProfileListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        navigateToDetail(profile: store.profiles[indexPath.row])
    }

    // Swipe to delete
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let deleteAction = UIContextualAction(style: .destructive, title: nil) { [weak self] _, _, completion in
            guard let self = self else { return }
            self.store.deleteProfile(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
            self.updateEmptyState()
            completion(true)
        }
        deleteAction.image           = UIImage(systemName: "trash.fill")
        deleteAction.backgroundColor = UIColor(hex: "#EF4444")

        let editAction = UIContextualAction(style: .normal, title: nil) { [weak self] _, _, completion in
            guard let self = self else { return }
            let profile = self.store.profiles[indexPath.row]
            let vc      = AddEditProfileViewController()
            vc.mode     = .edit(profile)
            vc.onSave   = { [weak self] updated in
                self?.store.updateProfile(updated)
                tableView.reloadRows(at: [indexPath], with: .automatic)
            }
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .pageSheet
            self.present(nav, animated: true)
            completion(true)
        }
        editAction.image           = UIImage(systemName: "pencil")
        editAction.backgroundColor = AppTheme.Colors.gradientStart

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
}
