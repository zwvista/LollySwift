//
//  MUnitWord.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/06/25.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MUnitWord: NSObject, Codable, MWordProtocol {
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

    static func getDataByTextbook(_ textbook: MTextbook, unitPartFrom: Int, unitPartTo: Int) -> Single<[MUnitWord]> {
        // SQL: SELECT * FROM vunitwords WHERE textbookid=? AND unitpart BETWEEN ? AND ? ORDER BY unitpart,seqnum
        let url = "\(CommonApi.urlAPI)vunitwords?filter=textbookid,eq,\(textbook.id)&filter=unitpart,bt,\(unitPartFrom),\(unitPartTo)&order=unitpart&order=seqnum"
        let o: Single<[MUnitWord]> = RestApi.getRecords(url: url)
        return o.do(onSuccess: { arr in
            arr.forEach { $0.textbook = textbook }
        })
    }

    static func getDataByTextbook(_ textbook: MTextbook) -> Single<[MUnitWord]> {
        // SQL: SELECT * FROM vunitwords WHERE textbookid=? ORDER BY wordid
        let url = "\(CommonApi.urlAPI)vunitwords?filter=textbookid,eq,\(textbook.id)&order=wordid"
        let o: Single<[MUnitWord]> = RestApi.getRecords(url: url)
        return o.map { arr in
            Dictionary(grouping: arr, by: \.wordid).values.compactMap { $0[0] }
        }.do(onSuccess: { arr in
            arr.forEach { $0.textbook = textbook }
        })
    }

    private static func setTextbook(_ o: Single<[MUnitWord]>, arrTextbooks: [MTextbook]) -> Single<[MUnitWord]> {
        return o.do(onSuccess: { arr in
            arr.forEach { row in
                row.textbook = arrTextbooks.first { $0.id == row.textbookid }!
            }
        })
    }

    static func getDataByLang(_ langid: Int, arrTextbooks: [MTextbook]) -> Single<[MUnitWord]> {
        // SQL: SELECT * FROM vtextbookwords WHERE langid=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=langid,eq,\(langid)&order=textbookid&order=unit&order=part&order=seqnum"
        return setTextbook(RestApi.getRecords(url: url), arrTextbooks: arrTextbooks)
    }

    static func getDataById(_ id: Int, arrTextbooks: [MTextbook]) -> Single<MUnitWord?> {
        // SQL: SELECT * FROM vunitwords WHERE id=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=id,eq,\(id)"
        return setTextbook(RestApi.getRecords(url: url), arrTextbooks: arrTextbooks).map { $0.isEmpty ? nil : $0[0] }
    }

    static func getDataByLangWord(langid: Int, word: String, arrTextbooks: [MTextbook]) -> Single<[MUnitWord]> {
        // SQL: SELECT * FROM vunitwords WHERE langid=? AND word=?
        let url = "\(CommonApi.urlAPI)vunitwords?filter=langid,eq,\(langid)&filter=word,eq,\(word.urlEncoded())"
        // Api is case insensitive
        return setTextbook(RestApi.getRecords(url: url).map { $0.filter { $0.word == word } }, arrTextbooks: arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) -> Single<()> {
        // SQL: UPDATE unitwords SET seqnum=? WHERE id=?
        let url = "\(CommonApi.urlAPI)unitwords/\(id)"
        let body = ["seqnum": seqnum]
        return RestApi.update(url: url, body: body).map { print($0) }
    }

    static func update(item: MUnitWord) -> Single<String> {
        // SQL: CALL unitwords_update
        let url = "\(CommonApi.urlSP)unitwords_update"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0); return $0.result }
    }

    static func create(item: MUnitWord) -> Single<Int> {
        // SQL: CALL unitwords_create
        let url = "\(CommonApi.urlSP)unitwords_create"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0); return Int($0.new_id!)! }
    }

    static func delete(item: MUnitWord) -> Single<()> {
        // SQL: CALL unitwords_delete
        let url = "\(CommonApi.urlSP)unitwords_delete"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0) }
    }
}

class MUnitWordEdit {
    let id: String
    let textbookname: String
    let UNITSTR_: BehaviorRelay<String>
    var unitstr: String { get { UNITSTR_.value } set { UNITSTR_.accept(newValue) } }
    let indexUNIT_: BehaviorRelay<Int>
    var indexUNIT: Int { get { indexUNIT_.value } set { indexUNIT_.accept(newValue) } }
    let PARTSTR_: BehaviorRelay<String>
    var partstr: String { get { PARTSTR_.value } set { PARTSTR_.accept(newValue) } }
    let indexPART_: BehaviorRelay<Int>
    var indexPART: Int { get { indexPART_.value } set { indexPART_.accept(newValue) } }
    let seqnum: BehaviorRelay<String>
    let wordid: String
    let word: BehaviorRelay<String>
    let note: BehaviorRelay<String>
    let famiid: String
    var correct: Int
    var total: Int
    let accuracy: BehaviorRelay<String>
    let words = BehaviorRelay(value: "")

    init(x: MUnitWord) {
        id = "\(x.id)"
        textbookname = x.textbookname
        UNITSTR_ = BehaviorRelay(value: x.unitstr)
        indexUNIT_ = BehaviorRelay(value: x.textbook.arrUnits.firstIndex { $0.value == x.unit } ?? -1)
        PARTSTR_ = BehaviorRelay(value: x.partstr)
        indexPART_ = BehaviorRelay(value: x.textbook.arrParts.firstIndex { $0.value == x.part } ?? -1)
        seqnum = BehaviorRelay(value: String(x.seqnum))
        wordid = "\(x.wordid)"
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

    func save(to x: MUnitWord) {
        if indexUNIT != -1 {
            x.unit = x.textbook.arrUnits[indexUNIT].value
        }
        if indexPART != -1 {
            x.part = x.textbook.arrUnits[indexPART].value
        }
        x.seqnum = Int(seqnum.value)!
        x.word = word.value
        x.note = note.value
        x.correct = correct
        x.total = total
    }
}
