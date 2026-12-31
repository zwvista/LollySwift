//
//  MUnitWord.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/06/25.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MUnitWords: HasRecords, @unchecked Sendable {
    typealias RecordType = MUnitWord
    dynamic var records = [MUnitWord]()
}

@objcMembers
class MUnitWord: NSObject, Codable, MWordProtocol, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var textbookid = 0
    dynamic var textbookname = ""
    dynamic var unit = 0
    dynamic var part = 0
    dynamic var seqnum = 0
    dynamic var wordid = 0
    dynamic var word = ""
    dynamic var note = ""
    dynamic var famiid = 0
    dynamic var correct = 0
    dynamic var total = 0

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case textbookid
        case textbookname
        case unit
        case part
        case seqnum
        case wordid
        case word
        case note
        case famiid
        case correct
        case total
    }

    unowned var textbook: MTextbook!
    var unitstr: String { textbook.unitstr(unit) }
    var partstr: String { textbook.partstr(part) }
    var unitpartseqnum: String { "\(unitstr)\n\(partstr)\n\(seqnum)" }
    var wordnote: String { word + (note.isEmpty ? "" : "(\(note))") }
    var accuracy: String { CommonApi.getAccuracy(correct: correct, total: total) }

    public override var description: String { "\(seqnum) \(word)" + (note.isEmpty ? "" : "(\(note))") }

    static func getDataByTextbook(_ textbook: MTextbook, unitPartFrom: Int, unitPartTo: Int) async -> [MUnitWord] {
        // SQL: SELECT * FROM vunitwords WHERE textbookid=? AND unitpart BETWEEN ? AND ? ORDER BY unitpart,seqnum
        let url = "\(CommonApi.urlAPI)vunitwords?filter=textbookid,eq,\(textbook.id)&filter=unitpart,bt,\(unitPartFrom),\(unitPartTo)&order=unitpart&order=seqnum"
        let o = await RestApi.getRecords(MUnitWords.self, url: url)
        o.forEach { $0.textbook = textbook }
        return o
    }

    static func getDataByTextbook(_ textbook: MTextbook) async -> [MUnitWord] {
        // SQL: SELECT * FROM vunitwords WHERE textbookid=? ORDER BY wordid
        let url = "\(CommonApi.urlAPI)vunitwords?filter=textbookid,eq,\(textbook.id)&order=wordid"
        let o = await RestApi.getRecords(MUnitWords.self, url: url)
        let arr = Dictionary(grouping: o, by: \.wordid).values.compactMap { $0[0] }
        arr.forEach { $0.textbook = textbook }
        return arr
    }

    private static func setTextbook(_ o: [MUnitWord], arrTextbooks: [MTextbook]) -> [MUnitWord] {
        o.forEach { row in
            row.textbook = arrTextbooks.first { $0.id == row.textbookid }!
        }
        return o
    }

    static func getDataByLang(_ langid: Int, arrTextbooks: [MTextbook]) async -> [MUnitWord] {
        // SQL: SELECT * FROM vtextbookwords WHERE langid=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=langid,eq,\(langid)&order=textbookid&order=unit&order=part&order=seqnum"
        return setTextbook(await RestApi.getRecords(MUnitWords.self, url: url), arrTextbooks: arrTextbooks)
    }

    static func getDataById(_ id: Int, arrTextbooks: [MTextbook]) async -> MUnitWord? {
        // SQL: SELECT * FROM vunitwords WHERE id=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=id,eq,\(id)"
        let arr = setTextbook(await RestApi.getRecords(MUnitWords.self, url: url), arrTextbooks: arrTextbooks)
        return arr.isEmpty ? nil : arr[0]
    }

    static func getDataByLangWord(langid: Int, word: String, arrTextbooks: [MTextbook]) async -> [MUnitWord] {
        // SQL: SELECT * FROM vunitwords WHERE langid=? AND word=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=langid,eq,\(langid)&filter=word,eq,\(word.urlEncoded())"
        // Api is case insensitive
        let records = await RestApi.getRecords(MUnitWords.self, url: url)
        return setTextbook(records.filter { $0.word == word }, arrTextbooks: arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) async {
        // SQL: UPDATE unitwords SET seqnum=? WHERE id=?
        let url = "\(CommonApi.urlAPI)unitwords/\(id)"
        let body = ["seqnum": seqnum]
        print(await RestApi.update(url: url, body: body))
    }

    static func update(item: MUnitWord) async -> String {
        // SQL: CALL unitwords_update
        let url = "\(CommonApi.urlSP)unitwords_update"
        let parameters = item.toParameters(isSP: true)
        let o = await RestApi.callSP(url: url, parameters: parameters)
        print(o)
        return o.result
    }

    static func create(item: MUnitWord) async -> Int {
        // SQL: CALL unitwords_create
        let url = "\(CommonApi.urlSP)unitwords_create"
        let parameters = item.toParameters(isSP: true)
        let o = await RestApi.callSP(url: url, parameters: parameters)
        print(o)
        return Int(o.new_id!)!
    }

    static func delete(item: MUnitWord) async {
        // SQL: CALL unitwords_delete
        let url = "\(CommonApi.urlSP)unitwords_delete"
        let parameters = item.toParameters(isSP: true)
        print(await RestApi.callSP(url: url, parameters: parameters))
    }
}

class MUnitWordEdit: ObservableObject {
    let id: String
    let textbookname: String
    @Published var unitstr: String
    @Published var indexUNIT: Int
    @Published var partstr: String
    @Published var indexPART: Int
    @Published var seqnum: String
    let wordid: String
    @Published var word: String
    @Published var note: String
    let famiid: String
    var correct: Int
    var total: Int
    @Published var accuracy: String
    @Published var words = ""

    init(x: MUnitWord) {
        id = "\(x.id)"
        textbookname = x.textbookname
        unitstr = x.unitstr
        indexUNIT = x.textbook.arrUnits.firstIndex { $0.value == x.unit } ?? -1
        partstr = x.partstr
        indexPART = x.textbook.arrParts.firstIndex { $0.value == x.part } ?? -1
        seqnum = String(x.seqnum)
        wordid = "\(x.wordid)"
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

    func save(to x: MUnitWord) {
        if indexUNIT != -1 {
            x.unit = x.textbook.arrUnits[indexUNIT].value
        }
        if indexPART != -1 {
            x.part = x.textbook.arrUnits[indexPART].value
        }
        x.seqnum = Int(seqnum)!
        x.word = word
        x.note = note
        x.correct = correct
        x.total = total
    }
}
