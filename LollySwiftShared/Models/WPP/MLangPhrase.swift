//
//  MLangPhrase.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangPhrase: NSObject, Codable, MPhraseProtocol {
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

    static func getDataByLang(_ langid: Int) -> Single<[MLangPhrase]> {
        // SQL: SELECT * FROM langphrases WHERE langid=?
        let url = "\(CommonApi.urlAPI)langphrases?filter=langid,eq,\(langid)&order=phrase"
        return RestApi.getRecords(url: url)
    }

    static func update(_ id: Int, translation: String) -> Single<()> {
        // SQL: UPDATE langphrases SET translation=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langphrases/\(id)"
        let body = ["translation": translation]
        return RestApi.update(url: url, body: body).map { print($0) }
    }

    static func update(item: MLangPhrase) -> Single<()> {
        // SQL: UPDATE langphrases SET phrase=?, translation=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langphrases/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MLangPhrase) -> Single<Int> {
        // SQL: INSERT INTO langphrases (langid, phrase, translation) VALUES (?,?,?)
        let url = "\(CommonApi.urlAPI)langphrases"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }

    static func delete(item: MLangPhrase) -> Single<()> {
        // SQL: CALL langphrases_delete
        let url = "\(CommonApi.urlSP)langphrases_delete"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0) }
    }
}

class MLangPhraseEdit {
    let id: String
    let phrase: BehaviorRelay<String>
    let translation: BehaviorRelay<String>

    init(x: MLangPhrase) {
        id = "\(x.id)"
        phrase = BehaviorRelay(value: x.phrase)
        translation = BehaviorRelay(value: x.translation)
    }

    func save(to x: MLangPhrase) {
        x.phrase = phrase.value
        x.translation = translation.value
    }
}
