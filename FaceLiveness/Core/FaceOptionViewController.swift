//
//  FaceOptionViewController.swift
//  FaceLiveness
//
//  Created by Puthsitha's HTB Mac Pro on 19/09/2025.
//

import UIKit
import FaceSDK

struct CatalogRow {
    let id: String
    let title: String
    let description: String?
}

class FaceOptionViewController: UIViewController {
    private var enButton: UIButton!
    private var kmButton: UIButton!
    
    private let tableData:[CatalogRow]  = [
        CatalogRow(id: "1", title: "Liveness", description: "This is the liveness for face recongine.")
    ]
    
    private enum Colors {
        static let title = UIColor(hex: "#469597")
        static let message = UIColor(hex: "#5BA199")
        static let background = UIColor(hex: "#E5E3E4")
        static let image = UIColor(hex: "#DDBEAA")
        static let lightGray = UIColor(hex: "#BBC6C8")
        static let text = UIColor(hex: "#663399")
        static let button = UIColor(hex: "#E5E3E4")
    }

    private enum Images {
        static var close: UIImage { UIImage(named: "close")! }
        static var success: UIImage { UIImage(named: "success")! }
    }

    private enum Fonts {
        static let title = UIFont(name: "Roboto-Italic", size: 35)!
        static let subtitle = UIFont(name: "Roboto-Italic", size: 30)!
        static let message = UIFont(name: "Roboto-Black", size: 25)!
        static let button = UIFont(name: "Roboto-Black", size: 40)!
    }

    
    lazy var tableView: UITableView = {
        var style: UITableView.Style = .grouped
        if #available(iOS 13, *) {
            style = .insetGrouped
        }

        let view = UITableView(frame: .zero, style: style)
        view.dataSource = self
        view.delegate = self
        view.estimatedSectionHeaderHeight = 30
        view.cellLayoutMarginsFollowReadableWidth = true
        view.register(CatalogTableViewCell.self, forCellReuseIdentifier: String(describing: CatalogTableViewCell.self))
        return view
    }()
    
    override func loadView() {
        view = tableView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        FaceSDK.service.initialize { success, error in
            if error == nil {
                print("FaceSDK initialized.")
            } else {
                print(error?.localizedDescription ?? "")
            }
        }

        title = "Face Liveness"
        navigationItem.largeTitleDisplayMode = .automatic
        setupLanguageButtons()
        updateLanguageHighlight()
    }
    
    private func setupLanguageButtons() {
        // EN Button
        enButton = UIButton(type: .custom)
        enButton.setImage(UIImage(named: "ic_english"), for: .normal)
        enButton.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        enButton.addTarget(self, action: #selector(didTapEnglish), for: .touchUpInside)
        let enItem = UIBarButtonItem(customView: enButton)
        
        // KM Button
        kmButton = UIButton(type: .custom)
        kmButton.setImage(UIImage(named: "ic_khmer"), for: .normal)
        kmButton.frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        kmButton.addTarget(self, action: #selector(didTapKhmer), for: .touchUpInside)
        let kmItem = UIBarButtonItem(customView: kmButton)
        
        // Add to navigation bar
        navigationItem.rightBarButtonItems = [kmItem, enItem]
    }
    
    private func updateLanguageHighlight() {
        let currentLang = LanguageManager.shared.currentLanguage
        
        // Reset styles
        [enButton, kmButton].forEach {
            $0?.layer.borderWidth = 0
            $0?.layer.borderColor = UIColor.clear.cgColor
            $0?.tintColor = .gray
        }
        
        // Highlight selected one
        if currentLang == "en" {
            enButton.layer.borderWidth = 2
            enButton.layer.borderColor = UIColor.systemBlue.cgColor
            enButton.tintColor = .systemBlue
        } else if currentLang == "km" {
            kmButton.layer.borderWidth = 2
            kmButton.layer.borderColor = UIColor.systemBlue.cgColor
            kmButton.tintColor = .systemBlue
        }
    }
    
    @objc private func didTapEnglish() {
        LanguageManager.shared.switchLanguage(to: "en")
        reloadRoot()
    }
    
    @objc private func didTapKhmer() {
        LanguageManager.shared.switchLanguage(to: "km")
        reloadRoot()
    }
    
    private func reloadRoot() {
        // Recreate root view controller to refresh UI texts
        if let window = UIApplication.shared.windows.first {
            let rootVC = UINavigationController(rootViewController: FaceOptionViewController())
            window.rootViewController = rootVC
            window.makeKeyAndVisible()
        }
    }
}

extension FaceOptionViewController: UITableViewDataSource, UITableViewDelegate{
    func numberOfSections(in tableView: UITableView) -> Int {
        tableData.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tableData.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: CatalogTableViewCell.self), for: indexPath) as! CatalogTableViewCell

        let row = tableData[indexPath.section]
        cell.setup(with: row)

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        defer { tableView.deselectRow(at: indexPath, animated: true) }
        
        let interfaceConfiguration = UIConfiguration {
            // Onboarding
            $0.setColor(Colors.background, forItem: .OnboardingScreenBackground)
            $0.setColor(Colors.message, forItem: .OnboardingScreenStartButtonBackground)
            $0.setColor(Colors.background, forItem: .OnboardingScreenStartButtonTitle)
            $0.setColor(Colors.title, forItem: .OnboardingScreenTitleLabelText)
            $0.setColor(Colors.lightGray, forItem: .OnboardingScreenSubtitleLabelText)
            $0.setColor(Colors.message, forItem: .OnboardingScreenMessageLabelsText)

//            $0.setImage(Images.close, forItem: .OnboardingScreenCloseButton)
            if #available(iOS 16.0, *) {
                $0.setImage(UIImage(systemName: "sun.max.trianglebadge.exclamationmark")!.withTintColor(.black, renderingMode: .alwaysOriginal),
                            forItem: .OnboardingScreenIllumination)
                $0.setImage(UIImage(systemName: "eyeglasses")!.withTintColor(.black, renderingMode: .alwaysOriginal),
                            forItem: .OnboardingScreenAccessories)
                $0.setImage(UIImage(systemName: "camera.viewfinder")!.withTintColor(.black, renderingMode: .alwaysOriginal),
                            forItem: .OnboardingScreenCameraLevel)
            } else {
                // Use your image assets.
            }
//            $0.setFont(Fonts.title, forItem: .OnboardingScreenTitleLabel)
//            $0.setFont(Fonts.subtitle, forItem: .OnboardingScreenSubtitleLabel)
//            $0.setFont(Fonts.message, forItem: .OnboardingScreenMessageLabels)
//            $0.setFont(Fonts.button, forItem: .OnboardingScreenStartButton)

            // Camera
            $0.setColor(Colors.title, forItem: .CameraScreenFrontHintLabelText)
            $0.setColor(Colors.background, forItem: .CameraScreenFrontHintLabelBackground)
            $0.setColor(Colors.title, forItem: .CameraScreenLightToolbarTint)

            $0.setColor(Colors.lightGray, forItem: .CameraScreenSectorActive)
            $0.setColor(Colors.title, forItem: .CameraScreenSectorTarget)
            $0.setColor(Colors.lightGray, forItem: .CameraScreenStrokeActive)
            $0.setColor(Colors.image, forItem: .CameraScreenStrokeNormal)

//            $0.setImage(Images.close, forItem: .CameraScreenCloseButton)

//            $0.setFont(Fonts.message, forItem: .CameraScreenHintLabel)

            $0.setColor(Colors.lightGray, forItem: .ProcessingScreenBackground)
            $0.setColor(Colors.title, forItem: .ProcessingScreenTitleLabel)
            $0.setColor(Colors.message, forItem: .ProcessingScreenProgress)
//            $0.setFont(Fonts.subtitle, forItem: .ProcessingScreenLabel)

            // Retry screen
//            $0.setImage(Images.close, forItem: .RetryScreenCloseButton)
            if #available(iOS 16.0, *) {
                let retryEnvImage = UIImage(systemName: "sun.max.trianglebadge.exclamationmark")!
                    .withTintColor(.black, renderingMode: .alwaysOriginal)
                $0.setImage(retryEnvImage, forItem: .RetryScreenHintEnvironment)
                let retryHintImage = UIImage(systemName: "face.smiling")!
                    .withTintColor(.black, renderingMode: .alwaysOriginal)
                $0.setImage(retryHintImage, forItem: .RetryScreenHintSubject)
            } else {
                // Use your image assets.
            }
            $0.setColor(Colors.background, forItem: .RetryScreenBackground)
            $0.setColor(Colors.title, forItem: .RetryScreenTitleLabelText)
            $0.setColor(Colors.lightGray, forItem: .RetryScreenSubtitleLabelText)
            $0.setColor(Colors.message, forItem: .RetryScreenHintLabelsText)
            $0.setColor(Colors.title, forItem: .RetryScreenRetryButtonBackground)
            $0.setColor(Colors.image, forItem: .RetryScreenRetryButtonTitle)

//            $0.setFont(Fonts.title, forItem: .RetryScreenTitleLabel)
//            $0.setFont(Fonts.subtitle, forItem: .RetryScreenSubtitleLabel)
//            $0.setFont(Fonts.message, forItem: .RetryScreenHintLabels)
//            $0.setFont(Fonts.button, forItem: .RetryScreenRetryButton)

            // Success screen
            $0.setImage(Images.success, forItem: .SuccessScreenImage)
            $0.setColor(Colors.lightGray, forItem: .SuccessScreenBackground)
        }

        FaceSDK.service.customization.configuration = interfaceConfiguration
        FaceSDK.service.localizationHandler = { localizationKey in
            // This will look up localization in `CustomLocalization.strings`.
            let result = NSLocalizedString(localizationKey, tableName: "CustomLocalization", comment: "")

            // Localization found in CustomLocalization.
            if result != localizationKey {
                return result
            }

            // Custom key lookup.
            // You can find all the keys listed in `.strings` located at `FaceSDK.framework/FaceSDK.bundle/` path.
//            if localizationKey == "hint.moveCloser" {
//                return "អ្នកដោះស្រាយ៖ ផ្លាស់ទីទៅជិត"
//            }

            // Fallback to default localization provided by SDK
            return nil
        }


        let configuration = LivenessConfiguration {
            $0.livenessType = .active
            $0.isCopyright = false
            $0.vibrateOnSteps = true
            $0.recordingProcess = .asynchronousUpload
//            $0.isCloseButtonEnabled = false
        }
        
        FaceSDK.service.startLiveness(from: self, animated: true, configuration: configuration) { response in
            if let error = response.error {
                print("Error : \(error.localizedDescription)")
                switch error {
                    case LivenessError.cancelled:
                        print("User cancelled the processing.")
                    case LivenessError.noLicense:
                        print("Web Service is missing a valid License.")
//                    case LivenessError.processingAttemptsEnded:
//                        print("Reached the number of possible attempts. See `RFSLivenessConfiguration.attemptsCount` for more information.")
                    case LivenessError.processingFailed:
                        print("Bad input data.")
                    case LivenessError.processingTimeout:
                        print("Processing finished by timeout.")
                    case LivenessError.apiCallFailed:
                        print("Web Service API call failed due to networking error or backend internal error.")
                    default:
                        break
                }
            }
            
            if case response.liveness = .passed {
                // continue with successful path.
                print("success respone : \(response)")
                print("respone description: \(response.description)")
                print("respone estimatedAge: \(response.estimatedAge?.doubleValue ?? 0)")
                print("respone image: \(response.image?.size ?? .zero)")
            }
            
        } completion: {
            print("Completion Action on Livenesss ")
        }
    }
}

final class CatalogTableViewCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setup(with row: CatalogRow) {
        textLabel?.font = .preferredFont(forTextStyle: .subheadline)
        textLabel?.numberOfLines = 0
        textLabel?.text = row.title

        detailTextLabel?.textColor = UIColor.darkGray
        detailTextLabel?.numberOfLines = 0
        detailTextLabel?.text = row.description
    }
}
