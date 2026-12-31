//
//  MWordPhrase.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2019/03/16.
//  Copyright © 2019 趙偉. All rights reserved.
//

import Foundation
import RxSwift

protocol MWordProtocol {
    var langid: Int { get set }
    var wordid: Int { get }
    var word: String { get set }
    var note: String { get set }
    var famiid: Int { get set }
}

protocol MPhraseProtocol {
    var langid: Int { get set }
    var phraseid: Int { get }
    var phrase: String { get set }
    var translation: String { get set }
}

@objcMembers
class MWordPhrase: NSObject, Codable {
    dynamic var id = 0
    dynamic var wordid = 0
    dynamic var phraseid = 0

    private static func getDataByWordPhrase(wordid: Int, phraseid: Int) -> Single<[MWordPhrase]> {
        // SQL: SELECT * FROM wordsphrases WHERE wordid=? AND phraseid=?
        let url = "\(CommonApi.urlAPI)wordsphrases?filter=wordid,eq,\(wordid)&filter=phraseid,eq,\(phraseid)"
        return RestApi.getRecords(url: url)
    }

    private static func create(item: MWordPhrase) -> Single<Int> {
        // SQL: INSERT INTO wordsphrases (wordid, phraseid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)wordsphrases"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }

    private static func delete(_ id: Int) -> Single<()> {
        // SQL: DELETE wordsphrases WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsphrases/\(id)"
        return RestApi.delete(url: url).map { print($0) }
    }

    static func deleteByWordId(_ wordid: Int) -> Single<()> {
        // SQL: DELETE wordsphrases WHERE wordid=?
        return getPhrasesByWordId(wordid).flatMap { arr in
            if !arr.isEmpty {
                return Single.just(())
            } else {
                let ids = arr.map { String($0.id) }.joined(separator: ",")
                let url = "\(CommonApi.urlAPI)wordsphrases/\(ids)"
                return RestApi.delete(url: url).map { print($0) }
            }
        }
    }

    static func deleteByPhraseId(_ phraseid: Int) -> Single<()> {
        // SQL: DELETE wordsphrases WHERE phraseid=?
        getWordsByPhraseId(phraseid).flatMap { arr in
            if arr.isEmpty {
                return Single.just(())
            } else {
                let ids = arr.map { String($0.id) }.joined(separator: ",")
                let url = "\(CommonApi.urlAPI)wordsphrases/\(ids)"
                return RestApi.delete(url: url).map { print($0) }
            }
        }
    }

    static func associate(wordid: Int, phraseid: Int) -> Single<()> {
        getDataByWordPhrase(wordid: wordid, phraseid: phraseid).flatMap { arr in
            if !arr.isEmpty {
                return Single.just(())
            } else {
                let item = MWordPhrase()
                item.wordid = wordid
                item.phraseid = phraseid
                return create(item: item).map { print($0) }
            }
        }
    }

    static func dissociate(wordid: Int, phraseid: Int) -> Single<()> {
        getDataByWordPhrase(wordid: wordid, phraseid: phraseid).flatMap { arr in
            var o = Single.just(())
            for v in arr {
                o = o.flatMap { delete(v.id) }
            }
            return o
        }
    }

    static func getPhrasesByWordId(_ wordid: Int) -> Single<[MLangPhrase]> {
        // SQL: SELECT * FROM vphrasesword WHERE wordid=?
        let url = "\(CommonApi.urlAPI)vphrasesword?filter=wordid,eq,\(wordid)"
        return RestApi.getRecords(url: url)
    }

    static func getWordsByPhraseId(_ phraseid: Int) -> Single<[MLangWord]> {
        // SQL: SELECT * FROM vwordsphrase WHERE phraseid=?
        let url = "\(CommonApi.urlAPI)vwordsphrase?filter=phraseid,eq,\(phraseid)"
        return RestApi.getRecords(url: url)
    }
}
