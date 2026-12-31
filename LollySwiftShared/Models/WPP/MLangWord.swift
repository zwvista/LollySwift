//
//  MLangWord.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/05.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangWord: NSObject, Codable, MWordProtocol {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var wordid: Int { id }
    dynamic var word = ""
    dynamic var note = ""
    dynamic var famiid = 0
    dynamic var correct = 0
    dynamic var total = 0

    var wordnote: String { word + (note.isEmpty ? "" : "(\(note))") }
    var accuracy: String { total == 0 ? "N/A" : "\(floor(Double(correct) / Double(total) * 1000) / 10)%" }

    override init() {
    }

    init(unititem: MUnitWord) {
        id = unititem.wordid
        langid = unititem.langid
        word = unititem.word
        note = unititem.note
        super.init()
    }

    static func getDataByLang(_ langid: Int) -> Single<[MLangWord]> {
        // SQL: SELECT * FROM langwords WHERE langid=?
        let url = "\(CommonApi.urlAPI)vlangwords?filter=langid,eq,\(langid)&order=word"
        return RestApi.getRecords(url: url)
    }

    static func update(_ id: Int, note: String) -> Single<()> {
        // SQL: UPDATE langwords SET note=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langwords/\(id)"
        let body = ["note": note]
        return RestApi.update(url: url, body: body).map { print($0) }
    }

    static func update(item: MLangWord) -> Single<()> {
        // SQL: UPDATE langwords SET word=?, note=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langwords/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MLangWord) -> Single<Int> {
        // SQL: INSERT INTO langwords (langid, word) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langwords"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }

    static func delete(item: MLangWord) -> Single<()> {
        // SQL: CALL langwords_delete
        let url = "\(CommonApi.urlSP)langwords_delete"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0) }
    }
}

class MLangWordEdit {
    let id: String
    let word: BehaviorRelay<String>
    let note: BehaviorRelay<String>
    let famiid: String
    var correct: Int
    var total: Int
    let accuracy: BehaviorRelay<String>

    init(x: MLangWord) {
        id = "\(x.id)"
        word = BehaviorRelay(value: x.word)
        note = BehaviorRelay(value: x.note)
        famiid = "\(x.famiid)"
        correct = x.correct
        total = x.total
        accuracy = BehaviorRelay(value: x.accuracy)
    }

    func clearAccuracy() {
        correct = 0
        total = 0
        accuracy.accept(CommonApi.getAccuracy(correct: correct, total: total))
    }

    func save(to x: MLangWord) {
        x.word = word.value
        x.note = note.value
        x.correct = correct
        x.total = total
    }
}
