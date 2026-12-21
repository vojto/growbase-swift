import Foundation

public extension GrowbaseClient {
    /// Call when the paywall actually becomes visible. Use a new version when its content changes.
    func trackPaywallViewed(id: String, version: String, products: [String], placement: String, offers: [String] = []) throws {
        try track("$paywall_viewed", properties: ["paywall_id": .string(id), "paywall_version": .string(version),
            "product_ids": .array(products.map(JSONValue.string)), "placement": .string(placement),
            "offer_ids": .array(offers.map(JSONValue.string))])
    }

    /// Use the same attempt ID for started and its outcome. Do not send error descriptions containing customer data.
    func trackPurchase(attemptID: String, productID: String, outcome: PurchaseOutcome,
                       paywallID: String? = nil, transactionID: String? = nil, errorCode: String? = nil) throws {
        var properties: [String: JSONValue] = ["attempt_id": .string(attemptID), "product_id": .string(productID),
            "outcome": .string(outcome.rawValue)]
        if let paywallID { properties["paywall_id"] = .string(paywallID) }
        if let transactionID { properties["transaction_id"] = .string(transactionID) }
        if let errorCode { properties["error_code"] = .string(errorCode) }
        try track("$purchase", properties: properties)
    }
}

public enum PurchaseOutcome: String, Sendable {
    case started, succeeded, cancelled, pending, failed
}
