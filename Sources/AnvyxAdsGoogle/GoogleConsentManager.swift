//
//  GoogleConsentManager.swift
//  AdsGoogle
//
//  Created by AnhPT on 13/07/2026.
//

import UIKit
import UserMessagingPlatform
import AnvyxAdsCore

/// UMP (User Messaging Platform) implementation of ``AnvyxAdsCore/ConsentManaging`` —
/// GDPR/consent gathering for Google ads.
@MainActor
public final class GoogleConsentManager: ConsentManaging {

    public init() {}

    public var status: AnvyxAdsCore.ConsentStatus {
        Self.map(ConsentInformation.shared.consentStatus)
    }

    public var canRequestAds: Bool {
        ConsentInformation.shared.canRequestAds
    }

    /// Refresh consent info and present the consent form if required, then return
    /// the resolved status.
    public func requestConsent() async -> AnvyxAdsCore.ConsentStatus {
        let parameters = RequestParameters()
        await withCheckedContinuation { continuation in
            ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) { _ in
                continuation.resume()
            }
        }
        if let viewController = Self.topViewController() {
            await withCheckedContinuation { continuation in
                ConsentForm.loadAndPresentIfRequired(from: viewController) { _ in
                    continuation.resume()
                }
            }
        }
        return status
    }

    private static func map(_ status: UserMessagingPlatform.ConsentStatus) -> AnvyxAdsCore.ConsentStatus {
        switch status {
        case .required:    return .required
        case .notRequired: return .notRequired
        case .obtained:    return .obtained
        default:           return .unknown
        }
    }

    private static func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        var top = windows.first(where: \.isKeyWindow)?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}
