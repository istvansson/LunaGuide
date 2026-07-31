import Foundation
import Combine
import StoreKit

enum SubscriptionError: LocalizedError {
    case productNotFound
    case verificationFailed

    var errorDescription: String? {
        switch self {
        case .productNotFound:    return "Product not found. Check your internet connection and try again."
        case .verificationFailed: return "Purchase verification failed. Please contact support."
        }
    }
}

@MainActor
class SubscriptionManager: ObservableObject {

    static let shared = SubscriptionManager()

    // isPro is persisted in UserDefaults so it survives restarts without
    // waiting for the async StoreKit entitlement check to complete.
    @Published var isPro: Bool {
        didSet { UserDefaults.standard.set(isPro, forKey: Self.isProCacheKey) }
    }
    @Published var isLoading = false

    private static let isProCacheKey = "luna_is_pro_cached"
    private var transactionListener: Task<Void, Never>?

    private init() {
        self.isPro = UserDefaults.standard.bool(forKey: Self.isProCacheKey)
        transactionListener = startTransactionListener()
        Task { await updateSubscriptionStatus() }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Transaction listener (handles renewals, cross-device purchases)

    private func startTransactionListener() -> Task<Void, Never> {
        Task(priority: .background) {
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                if Self.isProProduct(transaction.productID) {
                    await MainActor.run { self.isPro = true }
                }
                await transaction.finish()
            }
        }
    }

    // MARK: - Check current entitlements

    func updateSubscriptionStatus() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if Self.isProProduct(transaction.productID) {
                isPro = true
            }
        }
    }

    // MARK: - Purchase

    func purchase(productID: String = "lunaguide_pro_monthly") async throws -> Bool {
        isLoading = true
        defer { isLoading = false }

        let products = try await Product.products(for: [productID])
        guard let product = products.first else {
            throw SubscriptionError.productNotFound
        }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            guard case .verified(let transaction) = verification else {
                throw SubscriptionError.verificationFailed
            }
            await transaction.finish()
            await updateSubscriptionStatus()
            return true
        case .userCancelled, .pending:
            return false
        @unknown default:
            return false
        }
    }

    // MARK: - Restore

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        try await AppStore.sync()
        await updateSubscriptionStatus()
    }

    // MARK: - Helper

    private static func isProProduct(_ id: String) -> Bool {
        id == LunaConfig.proMonthlyProductID || id == LunaConfig.proYearlyProductID
    }
}
