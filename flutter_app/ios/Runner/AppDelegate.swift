import Flutter
import GoogleMobileAds
import UIKit
import google_mobile_ads

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
      engineBridge.pluginRegistry,
      factoryId: "listTile",
      nativeAdFactory: NativeAdFactoryListTile()
    )
  }
}

class NativeAdFactoryListTile: NSObject, FLTNativeAdFactory {
  func createNativeAd(
    _ nativeAd: GADNativeAd,
    customOptions: [AnyHashable: Any]? = nil
  ) -> GADNativeAdView? {
    let nativeAdView = GADNativeAdView()
    nativeAdView.backgroundColor = .clear

    // Icon container (44x44) + gold "Ad" badge
    let iconContainer = UIView()
    iconContainer.translatesAutoresizingMaskIntoConstraints = false

    let iconImageView = UIImageView()
    iconImageView.translatesAutoresizingMaskIntoConstraints = false
    iconImageView.contentMode = .scaleAspectFill
    iconImageView.clipsToBounds = true
    iconImageView.layer.cornerRadius = 8
    iconContainer.addSubview(iconImageView)

    let adBadge = UILabel()
    adBadge.translatesAutoresizingMaskIntoConstraints = false
    adBadge.text = "Ad"
    adBadge.font = UIFont.boldSystemFont(ofSize: 9)
    adBadge.textColor = .black
    adBadge.backgroundColor = UIColor(red: 1.0, green: 202.0 / 255.0, blue: 40.0 / 255.0, alpha: 1.0)
    adBadge.textAlignment = .center
    adBadge.layer.cornerRadius = 3
    adBadge.clipsToBounds = true
    iconContainer.addSubview(adBadge)

    // Text stack (headline + body)
    let headlineLabel = UILabel()
    headlineLabel.translatesAutoresizingMaskIntoConstraints = false
    headlineLabel.font = UIFont.boldSystemFont(ofSize: 14)
    headlineLabel.textColor = .label
    headlineLabel.numberOfLines = 1
    headlineLabel.lineBreakMode = .byTruncatingTail

    let bodyLabel = UILabel()
    bodyLabel.translatesAutoresizingMaskIntoConstraints = false
    bodyLabel.font = UIFont.systemFont(ofSize: 12)
    bodyLabel.textColor = .secondaryLabel
    bodyLabel.numberOfLines = 1
    bodyLabel.lineBreakMode = .byTruncatingTail

    let textStack = UIStackView(arrangedSubviews: [headlineLabel, bodyLabel])
    textStack.translatesAutoresizingMaskIntoConstraints = false
    textStack.axis = .vertical
    textStack.spacing = 2
    textStack.alignment = .leading

    // CTA Button (user interaction disabled so GADNativeAdView handles clicks)
    let ctaButton = UIButton(type: .system)
    ctaButton.translatesAutoresizingMaskIntoConstraints = false
    ctaButton.isUserInteractionEnabled = false
    ctaButton.backgroundColor = UIColor(red: 37.0 / 255.0, green: 99.0 / 255.0, blue: 235.0 / 255.0, alpha: 1.0)
    ctaButton.setTitleColor(.white, for: .normal)
    ctaButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
    ctaButton.layer.cornerRadius = 8
    ctaButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
    ctaButton.setContentHuggingPriority(.required, for: .horizontal)
    ctaButton.setContentCompressionResistancePriority(.required, for: .horizontal)

    nativeAdView.addSubview(iconContainer)
    nativeAdView.addSubview(textStack)
    nativeAdView.addSubview(ctaButton)

    NSLayoutConstraint.activate([
      iconContainer.leadingAnchor.constraint(equalTo: nativeAdView.leadingAnchor, constant: 14),
      iconContainer.centerYAnchor.constraint(equalTo: nativeAdView.centerYAnchor),
      iconContainer.widthAnchor.constraint(equalToConstant: 44),
      iconContainer.heightAnchor.constraint(equalToConstant: 44),

      iconImageView.topAnchor.constraint(equalTo: iconContainer.topAnchor),
      iconImageView.leadingAnchor.constraint(equalTo: iconContainer.leadingAnchor),
      iconImageView.trailingAnchor.constraint(equalTo: iconContainer.trailingAnchor),
      iconImageView.bottomAnchor.constraint(equalTo: iconContainer.bottomAnchor),

      adBadge.leadingAnchor.constraint(equalTo: iconContainer.leadingAnchor),
      adBadge.bottomAnchor.constraint(equalTo: iconContainer.bottomAnchor),
      adBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 18),
      adBadge.heightAnchor.constraint(equalToConstant: 13),

      textStack.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
      textStack.trailingAnchor.constraint(equalTo: ctaButton.leadingAnchor, constant: -10),
      textStack.centerYAnchor.constraint(equalTo: nativeAdView.centerYAnchor),

      ctaButton.trailingAnchor.constraint(equalTo: nativeAdView.trailingAnchor, constant: -14),
      ctaButton.centerYAnchor.constraint(equalTo: nativeAdView.centerYAnchor),
      ctaButton.heightAnchor.constraint(equalToConstant: 32),
      ctaButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 64),
    ])

    nativeAdView.iconView = iconImageView
    nativeAdView.headlineView = headlineLabel
    nativeAdView.bodyView = bodyLabel
    nativeAdView.callToActionView = ctaButton

    headlineLabel.text = nativeAd.headline

    if let body = nativeAd.body {
      bodyLabel.text = body
      bodyLabel.isHidden = false
    } else {
      bodyLabel.isHidden = true
    }

    if let icon = nativeAd.icon?.image {
      iconImageView.image = icon
      iconContainer.isHidden = false
    } else {
      iconContainer.isHidden = true
    }

    if let cta = nativeAd.callToAction {
      ctaButton.setTitle(cta, for: .normal)
      ctaButton.isHidden = false
    } else {
      ctaButton.isHidden = true
    }

    nativeAdView.nativeAd = nativeAd
    return nativeAdView
  }
}
