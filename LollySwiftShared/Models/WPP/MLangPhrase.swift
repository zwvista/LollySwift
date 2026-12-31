//
//  MLangPhrase.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangPhrases: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangPhrase
    dynamic var records = [MLangPhrase]()
}

@objcMembers
class MLangPhrase: NSObject, Codable, MPhraseProtocol, @unchecked Sendable {
    dynamic var id = 0
    dynamic var phraseid: Int { id }
    dynamic var langid = 0
    dynamic var phrase = ""
    dynamic var translation = ""

    override init() {
    }

    init(unititem: MUnitPhrase) {
        id = unititem.phraseid
        langid = unititem.langid
        phrase = unititem.phrase
        translation = unititem.translation
        super.init()
    }

    static func getDataByLang(_ langid: Int) async -> [MLangPhrase] {
        // SQL: SELECT * FROM langphrases WHERE langid=?
        let url = "\(CommonApi.urlAPI)langphrases?filter=langid,eq,\(langid)&order=phrase"
        return await RestApi.getRecords(MLangPhrases.self, url: url)
    }

    static func update(_ id: Int, translation: String) async {
        // SQL: UPDATE langphrases SET translation=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langphrases/\(id)"
        let body = ["translation": translation]
        print(await RestApi.update(url: url, body: body))
    }

    static func update(item: MLangPhrase) async {
        // SQL: UPDATE langphrases SET phrase=?, translation=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langphrases/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    static func create(item: MLangPhrase) async -> Int {
        // SQL: INSERT INTO langphrases (langid, phrase, translation) VALUES (?,?,?)
        let url = "\(CommonApi.urlAPI)langphrases"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }

    static func delete(item: MLangPhrase) async {
        // SQL: CALL langphrases_delete
        let url = "\(CommonApi.urlSP)langphrases_delete"
        let parameters = item.toParameters(isSP: true)
        print(await RestApi.callSP(url: url, parameters: parameters))
    }
}

class MLangPhraseEdit: ObservableObject {
    let id: String
    @Published var phrase: String
    @Published var translation: String

    init(x: MLangPhrase) {
        id = "\(x.id)"
        phrase = x.phrase
        translation = x.translation
    }

    func save(to x: MLangPhrase) {
        x.phrase = phrase
        x.translation = translation
    }
}
