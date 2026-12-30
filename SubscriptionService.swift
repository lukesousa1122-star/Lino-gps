import Foundation
import StoreKit
import Combine

@MainActor final class SubscriptionService: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var isPro = false
    @Published var statusMessage = "Checking subscription…"
    // Create this product in App Store Connect and replace with its exact product ID.
    let productID = "com.juno.gps.pro.monthly"

    func load() async {
        do { products = try await Product.products(for: [productID]) }
        catch { statusMessage = "Unable to load plans: \(error.localizedDescription)" }
        await refreshEntitlements()
    }
    func purchase() async {
        guard let product = products.first else { statusMessage = "Subscription product is not configured in App Store Connect."; return }
        do {
            let result = try await product.purchase()
            if case .success(let verification) = result {
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await refreshEntitlements()
            }
        } catch { statusMessage = "Purchase failed: \(error.localizedDescription)" }
    }
    func restore() async {
        do { try await AppStore.sync(); await refreshEntitlements() }
        catch { statusMessage = "Restore failed: \(error.localizedDescription)" }
    }
    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == productID,
               transaction.revocationDate == nil { active = true }
        }
        isPro = active
        statusMessage = active ? "Juno PRO is active" : "Juno Free"
    }
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result { case .verified(let safe): safe; case .unverified: throw StoreError.failedVerification }
    }
    enum StoreError: Error { case failedVerification }
}
