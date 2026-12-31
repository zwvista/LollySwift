//
//  MDictionary.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2014/11/07.
//  Copyright (c) 2014年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MDictionary: NSObject, Codable {
    dynamic var id = 0
    dynamic var dictid = 0
    dynamic var langidfrom = 0
    dynamic var langnamefrom = ""
    dynamic var langidto = 0
    dynamic var langnameto = ""
    dynamic var seqnum = 0
    dynamic var dicttypecode = 0
    dynamic var dicttypename = ""
    dynamic var dictname = ""
    dynamic var url = ""
    dynamic var chconv = ""
    dynamic var automation = ""
    dynamic var transform = ""
    dynamic var wait = 0
    dynamic var template = ""
    dynamic var template2 = ""

    enum CodingKeys : String, CodingKey {
        case id
        case dictid
        case langidfrom
        case langnamefrom
        case langidto
        case langnameto
        case seqnum
        case dicttypecode
        case dicttypename
        case dictname = "name"
        case url
        case chconv
        case automation
        case transform
        case wait
        case template
        case template2
    }

    override var description: String { dictname }

    func urlString(word: String, arrAutoCorrect: [MAutoCorrect]) -> String {
        let word2 = chconv == "basic" ? MAutoCorrect.autoCorrect(text: word, arrAutoCorrect: arrAutoCorrect, colFunc1: \.extended, colFunc2: \.basic) : word
        let url = url.replacingOccurrences(of: "{0}", with: word2.urlEncoded())
        print(url)
        return url
    }

    static func getDictsByLang(_ langid: Int) -> Single<[MDictionary]> {
        // SQL: SELECT * FROM vdictionaries WHERE langidfrom=?
        let url = "\(CommonApi.urlAPI)vdictionaries?filter=langidfrom,eq,\(langid)&order=seqnum&order=dictname"
        return RestApi.getRecords(url: url)
    }

    static func getDictsReferenceByLang(_ langid: Int) -> Single<[MDictionary]> {
        // SQL: SELECT * FROM vdictsreference WHERE langidfrom=?
        let url = "\(CommonApi.urlAPI)vdictsreference?filter=langidfrom,eq,\(langid)&order=seqnum&order=dictname"
        return RestApi.getRecords(url: url)
    }

    func htmlString(_ html: String, word: String, useTemplate2: Bool = false) -> String {
        let template = useTemplate2 && !template2.isEmpty ? template2 : template
        return CommonApi.extractText(from: html, transform: transform, template: template) { (text, template) in CommonApi.applyTemplate(template: template, word: word, text: text)
        }
    }

    static func getDictsNoteByLang(_ langid: Int) -> Single<[MDictionary]> {
        // SQL: SELECT * FROM vdictsnote WHERE langidfrom = ?
        let url = "\(CommonApi.urlAPI)vdictsnote?filter=langidfrom,eq,\(langid)"
        return RestApi.getRecords(url: url)
    }

    static func getDictsTranslationByLang(_ langid: Int) -> Single<[MDictionary]> {
        // SQL: SELECT * FROM vdictstranslation WHERE langidfrom = ?
        let url = "\(CommonApi.urlAPI)vdictstranslation?filter=langidfrom,eq,\(langid)"
        return RestApi.getRecords(url: url)
    }

    static func update(item: MDictionary) -> Single<()> {
        // SQL: UPDATE dictionaries SET dictid=?, langidfrom=?, langidto=?, name=?, seqnum=?, dicttypecode=?, url=?, chconv=?, automation=?, autojump=?, dicttable=?, transform=?, wait=?, template=?, template2=? WHERE id=?
        let url = "\(CommonApi.urlAPI)dictionaries/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MDictionary) -> Single<Int> {
        // SQL: INSERT INTO dictionaries (dictid, langidfrom, langidto, name, seqnum, dicttypecode, url, chconv, automation, autojump, dicttable, transform, wait, template, template2) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)
        let url = "\(CommonApi.urlAPI)dictionaries"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }
}
