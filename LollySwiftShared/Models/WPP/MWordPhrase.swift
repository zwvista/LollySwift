//
//  MWordPhrase.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2019/03/16.
//  Copyright © 2019 趙偉. All rights reserved.
//

import Foundation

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
class MWordPhrases: HasRecords, @unchecked Sendable {
    typealias RecordType = MWordPhrase
    dynamic var records = [MWordPhrase]()
}

@objcMembers
class MWordPhrase: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var wordid = 0
    dynamic var phraseid = 0

    private static func getDataByWordPhrase(wordid: Int, phraseid: Int) async -> [MWordPhrase] {
        // SQL: SELECT * FROM wordsphrases WHERE wordid=? AND phraseid=?
        let url = "\(CommonApi.urlAPI)wordsphrases?filter=wordid,eq,\(wordid)&filter=phraseid,eq,\(phraseid)"
        return await RestApi.getRecords(MWordPhrases.self, url: url)
    }

    private static func create(item: MWordPhrase) async -> Int {
        // SQL: INSERT INTO wordsphrases (wordid, phraseid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)wordsphrases"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }

    private static func delete(_ id: Int) async {
        // SQL: DELETE wordsphrases WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsphrases/\(id)"
        print(await RestApi.delete(url: url))
    }

    static func deleteByWordId(_ wordid: Int) async {
        // SQL: DELETE wordsphrases WHERE wordid=?
        let arr = await getPhrasesByWordId(wordid)
        if !arr.isEmpty {
            let ids = arr.map { String($0.id) }.joined(separator: ",")
            let url = "\(CommonApi.urlAPI)wordsphrases/\(ids)"
            print(await RestApi.delete(url: url))
        }
    }

    static func deleteByPhraseId(_ phraseid: Int) async {
        // SQL: DELETE wordsphrases WHERE phraseid=?
        let arr = await getWordsByPhraseId(phraseid)
        if !arr.isEmpty {
            let ids = arr.map { String($0.id) }.joined(separator: ",")
            let url = "\(CommonApi.urlAPI)wordsphrases/\(ids)"
            print(await RestApi.delete(url: url))
        }
    }

    static func associate(wordid: Int, phraseid: Int) async {
        let arr = await getDataByWordPhrase(wordid: wordid, phraseid: phraseid)
        if arr.isEmpty {
            let item = MWordPhrase()
            item.wordid = wordid
            item.phraseid = phraseid
            print(await create(item: item))
        }
    }

    static func dissociate(wordid: Int, phraseid: Int) async {
        let arr = await getDataByWordPhrase(wordid: wordid, phraseid: phraseid)
        for v in arr {
            await delete(v.id)
        }
    }

    static func getPhrasesByWordId(_ wordid: Int) async -> [MLangPhrase] {
        // SQL: SELECT * FROM vphrasesword WHERE wordid=?
        let url = "\(CommonApi.urlAPI)vphrasesword?filter=wordid,eq,\(wordid)"
        return await RestApi.getRecords(MLangPhrases.self, url: url)
    }

    static func getWordsByPhraseId(_ phraseid: Int) async -> [MLangWord] {
        // SQL: SELECT * FROM vwordsphrase WHERE phraseid=?
        let url = "\(CommonApi.urlAPI)vwordsphrase?filter=phraseid,eq,\(phraseid)"
        return await RestApi.getRecords(MLangWords.self, url: url)
    }
}
