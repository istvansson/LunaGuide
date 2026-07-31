import Foundation
import Combine
import SwiftUI

@MainActor
class SharedGroceryViewModel: ObservableObject {

    @Published var items: [SharedGroceryItem] = []
    @Published var isLoading = false
    @Published var newItemText = ""
    @Published var partnerPhone: String = ""
    @Published var phoneEditText: String = ""
    @Published var isEditingPhone = false
    @Published var errorMessage: String?

    private var pairId: String? { PartnerModeService.shared.storedPairId }
    private var deviceRole: String {
        UserDefaults.standard.string(forKey: "luna_partner_role") ?? "primary"
    }

    // MARK: - Mock helpers (DEBUG only)

    #if DEBUG
    private static let mockItemsKey  = "luna_mock_grocery_items"
    private static let mockPhoneKey  = "luna_mock_grocery_phone"

    private var isMock: Bool { PartnerModeService.shared.isMockMode }

    private var mockItems: [SharedGroceryItem] {
        get {
            guard let data = UserDefaults.standard.data(forKey: Self.mockItemsKey),
                  let list = try? JSONDecoder().decode([SharedGroceryItem].self, from: data)
            else { return [] }
            return list
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: Self.mockItemsKey)
            }
        }
    }

    private func saveMockItems() {
        mockItems = items
    }
    #endif

    // MARK: - Load

    func load() {
        guard pairId != nil else { return }

        #if DEBUG
        if isMock {
            items = mockItems
            partnerPhone = UserDefaults.standard.string(forKey: Self.mockPhoneKey) ?? ""
            phoneEditText = partnerPhone
            return
        }
        #endif

        guard let pairId else { return }
        isLoading = true

        Task {
            do {
                async let itemsFetch = BackendService.shared.fetchGroceryList(pairId: pairId)
                async let phoneFetch = BackendService.shared.fetchPartnerPhone(pairId: pairId)

                let (fetchedItems, fetchedPhone) = try await (itemsFetch, phoneFetch)
                items = fetchedItems
                partnerPhone = fetchedPhone ?? ""
                phoneEditText = partnerPhone
            } catch {
                errorMessage = "Could not load list."
            }
            isLoading = false
        }
    }

    // MARK: - Add item

    func addItem() {
        let text = newItemText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        newItemText = ""

        #if DEBUG
        if isMock {
            let iso = ISO8601DateFormatter().string(from: Date())
            let item = SharedGroceryItem(
                id: UUID().uuidString,
                name: text,
                isChecked: false,
                addedBy: deviceRole,
                createdAt: iso
            )
            items.append(item)
            saveMockItems()
            return
        }
        #endif

        guard let pairId else { return }

        Task {
            do {
                let item = try await BackendService.shared.addGroceryItem(
                    pairId: pairId,
                    name: text,
                    addedBy: deviceRole
                )
                items.append(item)
            } catch {
                errorMessage = "Could not add item."
            }
        }
    }

    // MARK: - Toggle check

    func toggleCheck(_ item: SharedGroceryItem) {
        let newState = !item.isChecked

        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx] = SharedGroceryItem(
                id: item.id,
                name: item.name,
                isChecked: newState,
                addedBy: item.addedBy,
                createdAt: item.createdAt
            )
        }

        #if DEBUG
        if isMock { saveMockItems(); return }
        #endif

        guard let pairId else { return }
        Task {
            try? await BackendService.shared.checkGroceryItem(
                pairId: pairId,
                itemId: item.id,
                isChecked: newState
            )
        }
    }

    // MARK: - Delete

    func deleteItem(_ item: SharedGroceryItem) {
        items.removeAll { $0.id == item.id }

        #if DEBUG
        if isMock { saveMockItems(); return }
        #endif

        guard let pairId else { return }
        Task {
            try? await BackendService.shared.deleteGroceryItem(
                pairId: pairId,
                itemId: item.id
            )
        }
    }

    // MARK: - Clear checked

    func clearChecked() {
        items.removeAll { $0.isChecked }

        #if DEBUG
        if isMock { saveMockItems(); return }
        #endif

        guard let pairId else { return }
        Task {
            try? await BackendService.shared.clearCheckedItems(pairId: pairId)
        }
    }

    // MARK: - Share as message

    func shareText() -> String {
        let unchecked = items.filter { !$0.isChecked }
        let lines = unchecked.map { "• \($0.name)" }.joined(separator: "\n")
        return "🛒 Luna Guide – Shopping list:\n\n\(lines)"
    }

    // MARK: - Phone

    func savePhone() {
        let phone = phoneEditText.trimmingCharacters(in: .whitespacesAndNewlines)
        partnerPhone = phone
        isEditingPhone = false

        #if DEBUG
        if isMock {
            UserDefaults.standard.set(phone, forKey: Self.mockPhoneKey)
            return
        }
        #endif

        guard let pairId else { return }
        Task {
            try? await BackendService.shared.savePartnerPhone(
                pairId: pairId,
                phone: phone
            )
        }
    }

    func callPartner() {
        let cleaned = partnerPhone
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")

        guard !cleaned.isEmpty,
              let url = URL(string: "tel://\(cleaned)") else { return }

        UIApplication.shared.open(url)
    }
}
