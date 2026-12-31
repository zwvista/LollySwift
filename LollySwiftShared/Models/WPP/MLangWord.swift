//
//  MLangWord.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/05.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MLangWords: HasRecords, @unchecked Sendable {
    typealias RecordType = MLangWord
    dynamic var records = [MLangWord]()
}

@objcMembers
class MLangWord: NSObject, Codable, MWordProtocol, @unchecked Sendable {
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

    static func getDataByLang(_ langid: Int) async -> [MLangWord] {
        // SQL: SELECT * FROM langwords WHERE langid=?
        let url = "\(CommonApi.urlAPI)vlangwords?filter=langid,eq,\(langid)&order=word"
        return await RestApi.getRecords(MLangWords.self, url: url)
    }

    static func update(_ id: Int, note: String) async {
        // SQL: UPDATE langwords SET note=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langwords/\(id)"
        let body = ["note": note]
        print(await RestApi.update(url: url, body: body))
    }

    static func update(item: MLangWord) async {
        // SQL: UPDATE langwords SET word=?, note=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langwords/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    static func create(item: MLangWord) async -> Int {
        // SQL: INSERT INTO langwords (langid, word) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langwords"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }

    static func delete(item: MLangWord) async {
        // SQL: CALL langwords_delete
        let url = "\(CommonApi.urlSP)langwords_delete"
        let parameters = item.toParameters(isSP: true)
        print(await RestApi.callSP(url: url, parameters: parameters))
    }
}

class MLangWordEdit: ObservableObject {
    let id: String
    @Published var word: String
    @Published var note: String
    let famiid: String
    var correct: Int
    var total: Int
    @Published var accuracy: String

    init(x: MLangWord) {
        id = "\"(x.id)"
        word = x.word
        note = x.note
        famiid = "\(x.famiid)"
        correct = x.correct
        total = x.total
        accuracy = x.accuracy
    }

    func clearAccuracy() {
        correct = 0
        total = 0
        accuracy = CommonApi.getAccuracy(correct: correct, total: total)
    }

    func save(to x: MLangWord) {
        x.word = word
        x.note = note
        x.correct = correct
        x.total = total
    }
}
