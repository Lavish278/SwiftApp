// Profile.swift
// ProfileManagerApp
// Data model for a user profile

import UIKit

// MARK: - Profile Model
struct Profile: Codable {
    var id: String
    var name: String
    var bio: String
    var imageData: Data?      // stored as Data for UserDefaults persistence

    // Convenience initializer
    init(id: String = UUID().uuidString, name: String, bio: String, imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.bio = bio
        self.imageData = imageData
    }

    // Helper to get UIImage from stored Data
    var image: UIImage? {
        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }
}

// MARK: - ProfileStore (Singleton for data management)
class ProfileStore {
    static let shared = ProfileStore()
    private let storageKey = "saved_profiles"

    var profiles: [Profile] = []

    private init() {
        loadProfiles()
        // Seed with demo data if empty
        if profiles.isEmpty {
            seedDemoData()
        }
    }

    // MARK: - CRUD Operations

    func addProfile(_ profile: Profile) {
        profiles.append(profile)
        saveProfiles()
    }

    func updateProfile(_ profile: Profile) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
            saveProfiles()
        }
    }

    func deleteProfile(at index: Int) {
        profiles.remove(at: index)
        saveProfiles()
    }

    // MARK: - Persistence

    func saveProfiles() {
        if let encoded = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    func loadProfiles() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Profile].self, from: data) {
            profiles = decoded
        }
    }

    // MARK: - Demo Seed Data

    private func seedDemoData() {
        let demo = [
            Profile(name: "Alex Johnson",
                    bio: "iOS Developer & UI/UX enthusiast. Love crafting beautiful apps and exploring the latest Swift features. Coffee addict ☕"),
            Profile(name: "Maria Garcia",
                    bio: "Freelance designer specializing in mobile interfaces. Passionate about clean, minimal design and accessibility. 🎨"),
            Profile(name: "James Chen",
                    bio: "Full-stack engineer by day, guitarist by night. Building tools that make developers' lives easier. Open source advocate. 🎸"),
        ]
        profiles = demo
        saveProfiles()
    }
}
