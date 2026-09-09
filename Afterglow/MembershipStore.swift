import StoreKit
import Observation

@MainActor @Observable
final class MembershipStore {
    static let yearlyID = "com.afterglow.app.plus.yearly"
    static let monthlyID = "com.afterglow.app.plus.monthly"
    static let productIDs: Set<String> = [yearlyID, monthlyID]
    private(set) var isPlus = false
    private(set) var products: [Product] = []
    private(set) var loading = false
    private(set) var purchasing = false
    var message: String?
    @ObservationIgnored private var transactionListener: Task<Void, Never>?

    deinit { transactionListener?.cancel() }

    func start() async {
        if transactionListener == nil {
            transactionListener = Task { [weak self] in
                for await result in Transaction.updates {
                    guard !Task.isCancelled else { return }
                    guard case .verified(let transaction) = result,
                          Self.productIDs.contains(transaction.productID) else { continue }
                    await self?.refreshEntitlements()
                    await transaction.finish()
                }
            }
        }
        await refreshEntitlements()
        await loadProducts()
    }

    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil,
               !transaction.isUpgraded,
               let expiration = transaction.expirationDate, expiration > .now {
                active = true
            }
        }
        isPlus = active
    }

    func loadProducts() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        do {
            products = try await Product.products(for: Self.productIDs).sorted { $0.price < $1.price }
        } catch {
            products = []
        }
    }

    func purchase(_ product: Product) async {
        guard !purchasing, Self.productIDs.contains(product.id) else { return }
        purchasing = true
        message = nil
        defer { purchasing = false }
        do {
            switch try await product.purchase() {
            case .success(let result):
                guard case .verified(let transaction) = result else {
                    message = "Apple couldn’t verify this purchase. Please try restoring your purchases."
                    return
                }
                await refreshEntitlements()
                await transaction.finish()
            case .pending:
                message = "Your purchase is awaiting approval. Plus will unlock automatically once Apple approves it."
            case .userCancelled:
                break
            @unknown default:
                message = "The purchase didn’t complete. Please try again."
            }
        } catch {
            message = "Your purchase couldn’t be completed. Please check your connection and try again."
        }
    }

    func restore() async {
        guard !purchasing else { return }
        purchasing = true
        defer { purchasing = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            message = isPlus ? "Your Plus membership has been restored." : "No active Plus membership was found for this Apple Account."
        } catch {
            message = "Your purchases couldn’t be restored. Please try again when you’re connected."
        }
    }
}
