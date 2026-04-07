// AddEditProfileViewController.swift
// ProfileManagerApp
// Modal form screen for creating or editing a profile

import UIKit

// Enum to represent two modes
enum ProfileMode {
    case add
    case edit(Profile)
}

class AddEditProfileViewController: UIViewController {

    // MARK: - Properties
    var mode: ProfileMode = .add
    var onSave: ((Profile) -> Void)?

    private var selectedImageData: Data?
    private var editingProfile: Profile?

    // MARK: - UI Elements

    private let scrollView: UIScrollView = {
        let s = UIScrollView()
        s.translatesAutoresizingMaskIntoConstraints = false
        s.keyboardDismissMode = .interactive
        return s
    }()

    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // Avatar picker
    private let avatarButton: UIButton = {
        let b = UIButton(type: .system)
        b.layer.cornerRadius = 60
        b.clipsToBounds      = true
        b.translatesAutoresizingMaskIntoConstraints = false
        b.backgroundColor    = AppTheme.Colors.gradientStart
        return b
    }()

    private let avatarInitialLabel: UILabel = {
        let l = UILabel()
        l.font          = AppTheme.Fonts.title(size: 48)
        l.textColor     = .white
        l.textAlignment = .center
        l.isUserInteractionEnabled = false
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode       = .scaleAspectFill
        iv.isUserInteractionEnabled = false
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let cameraIconView: UIView = {
        let v = UIView()
        v.backgroundColor   = AppTheme.Colors.gradientEnd
        v.layer.cornerRadius = 16
        v.isUserInteractionEnabled = false
        v.translatesAutoresizingMaskIntoConstraints = false

        let icon = UIImageView(image: UIImage(systemName: "camera.fill"))
        icon.tintColor = .white
        icon.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(icon)
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: v.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 16),
            icon.heightAnchor.constraint(equalToConstant: 16),
        ])
        return v
    }()

    private let avatarHintLabel: UILabel = {
        let l = UILabel()
        l.text          = "Tap to choose photo"
        l.font          = AppTheme.Fonts.caption(size: 12)
        l.textColor     = AppTheme.Colors.secondaryText
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    // Name field card
    private let nameCardView = AddEditProfileViewController.makeFieldCard()
    private let nameHeaderLabel = AddEditProfileViewController.makeFieldHeader("Full Name")
    private let nameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder     = "e.g. Alex Johnson"
        tf.font            = AppTheme.Fonts.subtitle(size: 16)
        tf.textColor       = AppTheme.Colors.primaryText
        tf.borderStyle     = .none
        tf.returnKeyType   = .next
        tf.autocorrectionType = .no
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    // Bio field card
    private let bioCardView = AddEditProfileViewController.makeFieldCard()
    private let bioHeaderLabel = AddEditProfileViewController.makeFieldHeader("Bio")
    private let bioTextView: UITextView = {
        let tv = UITextView()
        tv.font          = AppTheme.Fonts.body(size: 15)
        tv.textColor     = AppTheme.Colors.primaryText
        tv.backgroundColor = .clear
        tv.isScrollEnabled = false
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let bioPlaceholderLabel: UILabel = {
        let l = UILabel()
        l.text      = "Tell us about yourself…"
        l.font      = AppTheme.Fonts.body(size: 15)
        l.textColor = UIColor.systemGray3
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let saveButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Save Profile", for: .normal)
        b.titleLabel?.font  = AppTheme.Fonts.subtitle(size: 17)
        b.layer.cornerRadius = 16
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    // MARK: - Factory Helpers

    private static func makeFieldCard() -> UIView {
        let v = UIView()
        v.backgroundColor   = AppTheme.Colors.cardBackground
        v.layer.cornerRadius = 16
        v.translatesAutoresizingMaskIntoConstraints = false
        AppTheme.applyShadow(to: v, opacity: 0.07, radius: 10)
        return v
    }

    private static func makeFieldHeader(_ text: String) -> UILabel {
        let l = UILabel()
        l.text      = text.uppercased()
        l.font      = AppTheme.Fonts.caption(size: 11)
        l.textColor = AppTheme.Colors.secondaryText
        l.letterSpacing(1.2)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupUI()
        loadExistingData()
        setupKeyboardHandling()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        saveButton.applyGradient()
        AppTheme.applyShadow(to: saveButton, opacity: 0.25, radius: 12, offset: CGSize(width: 0, height: 6))
    }

    // MARK: - Navigation Bar

    private func setupNavigationBar() {
        switch mode {
        case .add:
            title = "New Profile"
        case .edit(let p):
            title = "Edit Profile"
            editingProfile = p
        }

        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelTapped))
        navigationItem.leftBarButtonItem = cancelButton

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppTheme.Colors.gradientStart
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white, .font: AppTheme.Fonts.subtitle(size: 18)]
        navigationController?.navigationBar.standardAppearance   = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor            = .white
    }

    // MARK: - UI Setup

    private func setupUI() {
        view.backgroundColor = AppTheme.Colors.background

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        // Avatar area
        contentView.addSubview(avatarButton)
        avatarButton.addSubview(avatarImageView)
        avatarButton.addSubview(avatarInitialLabel)
        contentView.addSubview(cameraIconView)
        contentView.addSubview(avatarHintLabel)

        // Name card
        contentView.addSubview(nameCardView)
        nameCardView.addSubview(nameHeaderLabel)
        nameCardView.addSubview(nameTextField)

        // Bio card
        contentView.addSubview(bioCardView)
        bioCardView.addSubview(bioHeaderLabel)
        bioCardView.addSubview(bioTextView)
        bioCardView.addSubview(bioPlaceholderLabel)

        // Save button
        contentView.addSubview(saveButton)

        avatarButton.addTarget(self, action: #selector(avatarTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        bioTextView.delegate = self
        nameTextField.delegate = self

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

            // Avatar
            avatarButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 32),
            avatarButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarButton.widthAnchor.constraint(equalToConstant: 120),
            avatarButton.heightAnchor.constraint(equalToConstant: 120),

            avatarImageView.topAnchor.constraint(equalTo: avatarButton.topAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: avatarButton.leadingAnchor),
            avatarImageView.trailingAnchor.constraint(equalTo: avatarButton.trailingAnchor),
            avatarImageView.bottomAnchor.constraint(equalTo: avatarButton.bottomAnchor),

            avatarInitialLabel.centerXAnchor.constraint(equalTo: avatarButton.centerXAnchor),
            avatarInitialLabel.centerYAnchor.constraint(equalTo: avatarButton.centerYAnchor),

            cameraIconView.trailingAnchor.constraint(equalTo: avatarButton.trailingAnchor, constant: 2),
            cameraIconView.bottomAnchor.constraint(equalTo: avatarButton.bottomAnchor, constant: 2),
            cameraIconView.widthAnchor.constraint(equalToConstant: 32),
            cameraIconView.heightAnchor.constraint(equalToConstant: 32),

            avatarHintLabel.topAnchor.constraint(equalTo: avatarButton.bottomAnchor, constant: 8),
            avatarHintLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            // Name card
            nameCardView.topAnchor.constraint(equalTo: avatarHintLabel.bottomAnchor, constant: 28),
            nameCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            nameHeaderLabel.topAnchor.constraint(equalTo: nameCardView.topAnchor, constant: 14),
            nameHeaderLabel.leadingAnchor.constraint(equalTo: nameCardView.leadingAnchor, constant: 16),
            nameHeaderLabel.trailingAnchor.constraint(equalTo: nameCardView.trailingAnchor, constant: -16),

            nameTextField.topAnchor.constraint(equalTo: nameHeaderLabel.bottomAnchor, constant: 6),
            nameTextField.leadingAnchor.constraint(equalTo: nameCardView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: nameCardView.trailingAnchor, constant: -16),
            nameTextField.bottomAnchor.constraint(equalTo: nameCardView.bottomAnchor, constant: -14),
            nameTextField.heightAnchor.constraint(equalToConstant: 28),

            // Bio card
            bioCardView.topAnchor.constraint(equalTo: nameCardView.bottomAnchor, constant: 16),
            bioCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            bioCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            bioHeaderLabel.topAnchor.constraint(equalTo: bioCardView.topAnchor, constant: 14),
            bioHeaderLabel.leadingAnchor.constraint(equalTo: bioCardView.leadingAnchor, constant: 16),
            bioHeaderLabel.trailingAnchor.constraint(equalTo: bioCardView.trailingAnchor, constant: -16),

            bioTextView.topAnchor.constraint(equalTo: bioHeaderLabel.bottomAnchor, constant: 4),
            bioTextView.leadingAnchor.constraint(equalTo: bioCardView.leadingAnchor, constant: 11),
            bioTextView.trailingAnchor.constraint(equalTo: bioCardView.trailingAnchor, constant: -16),
            bioTextView.bottomAnchor.constraint(equalTo: bioCardView.bottomAnchor, constant: -14),
            bioTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80),

            bioPlaceholderLabel.topAnchor.constraint(equalTo: bioTextView.topAnchor, constant: 8),
            bioPlaceholderLabel.leadingAnchor.constraint(equalTo: bioTextView.leadingAnchor, constant: 5),

            // Save button
            saveButton.topAnchor.constraint(equalTo: bioCardView.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            saveButton.heightAnchor.constraint(equalToConstant: 54),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
        ])
    }

    // MARK: - Load Data

    private func loadExistingData() {
        if case .edit(let profile) = mode {
            nameTextField.text = profile.name
            bioTextView.text   = profile.bio
            bioPlaceholderLabel.isHidden = !profile.bio.isEmpty

            if let img = profile.image {
                avatarImageView.image = img
                avatarInitialLabel.text = nil
            } else {
                avatarInitialLabel.text = String(profile.name.prefix(1)).uppercased()
            }
        } else {
            avatarInitialLabel.text = "+"
        }
    }

    // MARK: - Keyboard

    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            scrollView.contentInset.bottom = frame.height + 20
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    // MARK: - Actions

    @objc private func avatarTapped() {
        avatarButton.animateTap()

        let picker = UIImagePickerController()
        picker.delegate         = self
        picker.allowsEditing    = true

        let alert = UIAlertController(title: "Profile Photo", message: nil, preferredStyle: .actionSheet)
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            alert.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
                picker.sourceType = .camera
                self.present(picker, animated: true)
            })
        }
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in
            picker.sourceType = .photoLibrary
            self.present(picker, animated: true)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    @objc private func saveTapped() {
        guard let name = nameTextField.text, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            shakeField(nameCardView)
            return
        }
        let bio = bioTextView.text ?? ""
        saveButton.animateTap()

        var profile: Profile
        if case .edit(let existing) = mode {
            profile = Profile(id: existing.id, name: name.trimmingCharacters(in: .whitespaces),
                              bio: bio.trimmingCharacters(in: .whitespaces),
                              imageData: selectedImageData ?? existing.imageData)
        } else {
            profile = Profile(name: name.trimmingCharacters(in: .whitespaces),
                              bio: bio.trimmingCharacters(in: .whitespaces),
                              imageData: selectedImageData)
        }
        onSave?(profile)
        dismiss(animated: true)
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    private func shakeField(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.4
        animation.values   = [-8, 8, -6, 6, -4, 4, 0]
        view.layer.add(animation, forKey: "shake")
        view.layer.borderColor = UIColor(hex: "#EF4444").cgColor
        view.layer.borderWidth = 1.5

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            view.layer.borderWidth = 0
        }
    }
}

// MARK: - UITextViewDelegate

extension AddEditProfileViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        bioPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}

// MARK: - UITextFieldDelegate

extension AddEditProfileViewController: UITextFieldDelegate {
    func textFieldDidChangeSelection(_ textField: UITextField) {
        let text = textField.text ?? ""
        let initial = String(text.prefix(1)).uppercased()
        avatarInitialLabel.text = initial.isEmpty ? "+" : initial
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        bioTextView.becomeFirstResponder()
        return true
    }
}

// MARK: - UIImagePickerControllerDelegate

extension AddEditProfileViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        if let edited = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage {
            avatarImageView.image   = edited
            avatarInitialLabel.text = nil
            selectedImageData       = edited.jpegData(compressionQuality: 0.8)
        }
        picker.dismiss(animated: true)
    }
}

// MARK: - UILabel letter spacing helper

extension UILabel {
    func letterSpacing(_ spacing: CGFloat) {
        guard let text = text else { return }
        attributedText = NSAttributedString(string: text, attributes: [.kern: spacing])
    }
}
