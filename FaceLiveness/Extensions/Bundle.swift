//
//  Bundle.swift
//  FaceLiveness
//
//  Created by Puthsitha's HTB Mac Pro on 25/09/2025.
//

import Foundation
private var bundleKey: UInt8 = 0

extension Bundle {
    class func setLanguage(_ language: String) {
        defer { object_setClass(Bundle.main, PrivateBundle.self) }
        objc_setAssociatedObject(Bundle.main, &bundleKey, language, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    private class PrivateBundle: Bundle {
        override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
            if let lang = objc_getAssociatedObject(Bundle.main, &bundleKey) as? String,
               let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
               let bundle = Bundle(path: path) {
                return bundle.localizedString(forKey: key, value: value, table: tableName)
            }
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
    }
}
