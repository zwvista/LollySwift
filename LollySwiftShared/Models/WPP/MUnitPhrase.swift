//
//  MUnitPhrase.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/07.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MUnitPhrase: NSObject, Codable, MPhraseProtocol {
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

    static func getDataByTextbook(_ textbook: MTextbook, unitPartFrom: Int, unitPartTo: Int) -> Single<[MUnitPhrase]> {
        // SQL: SELECT * FROM vunitphrases WHERE textbookid=? AND unitpart BETWEEN ? AND ? ORDER BY unitpart,seqnum
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=textbookid,eq,\(textbook.id)&filter=unitpart,bt,\(unitPartFrom),\(unitPartTo)&order=unitpart&order=seqnum"
        let o: Single<[MUnitPhrase]> = RestApi.getRecords(url: url)
        return o.do(onSuccess: { arr in
            arr.forEach { $0.textbook = textbook }
        })
    }

    static func getDataByTextbook(_ textbook: MTextbook) -> Single<[MUnitPhrase]> {
        // SQL: SELECT * FROM vunitphrases WHERE textbookid=? ORDER BY phraseid
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=textbookid,eq,\(textbook.id)&order=phraseid"
        let o: Single<[MUnitPhrase]> = RestApi.getRecords(url: url)
        return o.do(onSuccess: { arr in
            arr.forEach { $0.textbook = textbook }
        })
    }

    private static func setTextbook(_ o: Single<[MUnitPhrase]>, arrTextbooks: [MTextbook]) -> Single<[MUnitPhrase]> {
        return o.map { arr in
            Dictionary(grouping: arr, by: \.phraseid).values.compactMap { $0[0] }
        }.do(onSuccess: { arr in
            arr.forEach { row in
                row.textbook = arrTextbooks.first { $0.id == row.textbookid }!
            }
        })
    }

    static func getDataByLang(_ langid: Int, arrTextbooks: [MTextbook]) -> Single<[MUnitPhrase]> {
        // SQL: SELECT * FROM vtextbookphrases WHERE langid=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=langid,eq,\(langid)&order=textbookid&order=unit&order=part&order=seqnum"
        return setTextbook(RestApi.getRecords(url: url), arrTextbooks: arrTextbooks)
    }

    static func getDataById(_ id: Int, arrTextbooks: [MTextbook]) -> Single<MUnitPhrase?> {
        // SQL: SELECT * FROM vunitphrases WHERE id=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=id,eq,\(id)"
        return setTextbook(RestApi.getRecords(url: url), arrTextbooks: arrTextbooks).map { $0.isEmpty ? nil : $0[0] }
    }

    static func getDataByLangPhrase(langid: Int, phrase: String, arrTextbooks: [MTextbook]) -> Single<[MUnitPhrase]> {
        // SQL: SELECT * FROM vunitphrases WHERE langid=? AND phrase=?
        let url = "\(CommonApi.urlAPI)vunitphrases?filter=langid,eq,\(langid)&filter=phrase,eq,\(phrase.urlEncoded())"
        // Api is case insensitive
        return setTextbook(RestApi.getRecords(url: url).map { $0.filter { $0.phrase == phrase } }, arrTextbooks: arrTextbooks)
    }

    static func update(_ id: Int, seqnum: Int) -> Single<()> {
        // SQL: UPDATE unitphrases SET seqnum=? WHERE id=?
        let url = "\(CommonApi.urlAPI)unitphrases/\(id)"
        let body = ["seqnum": seqnum]
        return RestApi.update(url: url, body: body).map { print($0) }
    }

    static func update(item: MUnitPhrase) -> Single<()> {
        // SQL: CALL unitphrases_update
        let url = "\(CommonApi.urlSP)unitphrases_update"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0) }
    }

    static func create(item: MUnitPhrase) -> Single<Int> {
        // SQL: CALL unitphrases_create
        let url = "\(CommonApi.urlSP)unitphrases_create"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0); return Int($0.new_id!)! }
    }

    static func delete(item: MUnitPhrase) -> Single<()> {
        // SQL: CALL unitphrases_delete
        let url = "\(CommonApi.urlSP)unitphrases_delete"
        let parameters = item.toParameters(isSP: true)
        return RestApi.callSP(url: url, parameters: parameters).map { print($0) }
    }
}

class MUnitPhraseEdit {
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
    let phraseid: String
    let phrase: BehaviorRelay<String>
    let translation: BehaviorRelay<String>
    let phrases = BehaviorRelay(value: "")

    init(x: MUnitPhrase) {
        id = "\(x.id)"
        textbookname = x.textbookname
        UNITSTR_ = BehaviorRelay(value: x.unitstr)
        indexUNIT_ = BehaviorRelay(value: x.textbook.arrUnits.firstIndex { $0.value == x.unit } ?? -1)
        PARTSTR_ = BehaviorRelay(value: x.partstr)
        indexPART_ = BehaviorRelay(value: x.textbook.arrParts.firstIndex { $0.value == x.part } ?? -1)
        seqnum = BehaviorRelay(value: String(x.seqnum))
        phraseid = "\(x.phraseid)"
        phrase = BehaviorRelay(value: x.phrase)
        translation = BehaviorRelay(value: x.translation)
    }

    func save(to x: MUnitPhrase) {
        if indexUNIT != -1 {
            x.unit = x.textbook.arrUnits[indexUNIT].value
        }
        if indexPART != -1 {
            x.part = x.textbook.arrUnits[indexPART].value
        }
        x.seqnum = Int(seqnum.value)!
        x.phrase = phrase.value
        x.translation = translation.value
    }
}
