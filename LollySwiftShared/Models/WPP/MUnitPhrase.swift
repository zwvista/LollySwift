//
//  MUnitPhrase.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MUnitPhrases: HasRecords, @unchecked Sendable {
    typealias RecordType = MUnitPhrase
    dynamic var records = [MUnitPhrase]()
}

@objcMembers
class MUnitPhrase: NSObject, Codable, MPhraseProtocol, @unchecked Sendable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var textbookid = 0
    dynamic var textbookname = ""
    dynamic var unit = 0
    dynamic var part = 0
    dynamic var seqnum = 0
    dynamic var phraseid = 0
    dynamic var phrase = ""
    dynamic var translation = ""

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case textbookid
        case textbookname
        case unit
        case part
        case seqnum
        case phraseid
        case phrase
        case translation
    }

    unowned var textbook: MTextbook!
    var unitstr: String { textbook.unitstr(unit) }
    var partstr: String { textbook.partstr(part) }
    var unitpartseqnum: String { "\(unitstr)\n\(partstr)\n\(seqnum)" }

    static func getDataByTextbook(_ textbook: MTextbook, unitPartFrom: Int, unitPartTo: Int) async -> [MUnitPhrase] {
        // SQL: SELECT * FROM vunitphrases WHERE textbookid=? AND unitpart BETWEEN ? AND ? ORDER BY unitpart,seqnum
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=textbookid,eq,\(textbook.id)&filter=unitpart,bt,\(unitPartFrom),\(unitPartTo)&order=unitpart&order=seqnum"
        let o = await RestApi.getRecords(MUnitPhrases.self, url: url)
        o.forEach { $0.textbook = textbook }
        return o
    }

    static func getDataByTextbook(_ textbook: MTextbook) async -> [MUnitPhrase] {
        // SQL: SELECT * FROM vunitphrases WHERE textbookid=? ORDER BY phraseid
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=textbookid,eq,\(textbook.id)&order=phraseid"
        let o = await RestApi.getRecords(MUnitPhrases.self, url: url)
        o.forEach { $0.textbook = textbook }
        return o
    }

    private static func setTextbook(_ o: [MUnitPhrase], arrTextbooks: [MTextbook]) -> [MUnitPhrase] {
        let arr = Dictionary(grouping: o, by: \.phraseid).values.compactMap { $0[0] }
        arr.forEach { row in
            row.textbook = arrTextbooks.first { $0.id == row.textbookid }!
        }
        return arr
    }

    static func getDataByLang(_ langid: Int, arrTextbooks: [MTextbook]) async -> [MUnitPhrase] {
        // SQL: SELECT * FROM vtextbookphrases WHERE langid=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=langid,eq,\(langid)&order=textbookid&order=unit&order=part&order=seqnum"
        return setTextbook(await RestApi.getRecords(MUnitPhrases.self, url: url), arrTextbooks: arrTextbooks)
    }

    static func getDataById(_ id: Int, arrTextbooks: [MTextbook]) async -> MUnitPhrase? {
        // SQL: SELECT * FROM vunitphrases WHERE id=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=id,eq,\(id)"
        let arr = setTextbook(await RestApi.getRecords(MUnitPhrases.self, url: url), arrTextbooks: arrTextbooks)
        return arr.isEmpty ? nil : arr[0]
    }

    static func getDataByLangPhrase(langid: Int, phrase: String, arrTextbooks: [MTextbook]) async -> [MUnitPhrase] {
        // SQL: SELECT * FROM vunitphrases WHERE langid=? AND phrase=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=langid,eq,\(langid)&filter=phrase,eq,\(phrase.urlEncoded())"
        // Api is case insensitive
        let records = await RestApi.getRecords(MUnitPhrases.self, url: url)
        return setTextbook(records.filter { $0.phrase == phrase }, arrTextbooks: arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) async {
        // SQL: UPDATE unitphrases SET seqnum=? WHERE id=?
        let url = "\(CommonApi.urlAPI)unitphrases/\(id)"
        let body = ["seqnum": seqnum]
        print(await RestApi.update(url: url, body: body))
    }

    static func update(item: MUnitPhrase) async {
        // SQL: CALL unitphrases_update
        let url = "\(CommonApi.urlSP)unitphrases_update"
        let parameters = item.toParameters(isSP: true)
        print(await RestApi.callSP(url: url, parameters: parameters))
    }

    static func create(item: MUnitPhrase) async -> Int {
        // SQL: CALL unitphrases_create
        let url = "\(CommonApi.urlSP)unitphrases_create"
        let parameters = item.toParameters(isSP: true)
        let o = await RestApi.callSP(url: url, parameters: parameters)
        print(o)
        return Int(o.new_id!)!
    }

    static func delete(item: MUnitPhrase) async {
        // SQL: CALL unitphrases_delete
        let url = "\(CommonApi.urlSP)unitphrases_delete"
        let parameters = item.toParameters(isSP: true)
        print(await RestApi.callSP(url: url, parameters: parameters))
    }
}

class MUnitPhraseEdit: ObservableObject {
    let id: String
    let textbookname: String
    @Published var unitstr: String
    @Published var indexUNIT: Int
    @Published var partstr: String
    @Published var indexPART: Int
    @Published var seqnum: String
    let phraseid: String
    @Published var phrase: String
    @Published var translation: String
    @Published var phrases = ""

    init(x: MUnitPhrase) {
        id = "\(x.id)"
        textbookname = x.textbookname
        unitstr = x.unitstr
        indexUNIT = x.textbook.arrUnits.firstIndex { $0.value == x.unit } ?? -1
        partstr = x.partstr
        indexPART = x.textbook.arrParts.firstIndex { $0.value == x.part } ?? -1
        seqnum = String(x.seqnum)
        phraseid = "\(x.phraseid)"
        phrase = x.phrase
        translation = x.translation
    }

    func save(to x: MUnitPhrase) {
        if indexUNIT != -1 {
            x.unit = x.textbook.arrUnits[indexUNIT].value
        }
        if indexPART != -1 {
            x.part = x.textbook.arrUnits[indexPART].value
        }
        x.seqnum = Int(seqnum)!
        x.phrase = phrase
        x.translation = translation
    }
}
