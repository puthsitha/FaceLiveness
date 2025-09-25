//
//  File.swift
//  FaceLiveness
//
//  Created by Puthsitha's HTB Mac Pro on 25/09/2025.
//

import Foundation

class LanguageManager {
    static let shared = LanguageManager()
    private let key = "selectedLanguage"

    var currentLanguage: String {
        return UserDefaults.standard.string(forKey: key) ?? "en" // default is English
    }
    
    func switchLanguage(to lang: String) {
        UserDefaults.standard.set(lang, forKey: key)
        UserDefaults.standard.synchronize()
    }
}
