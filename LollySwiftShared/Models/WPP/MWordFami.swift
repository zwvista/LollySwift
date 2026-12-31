//
//  MWordFami.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/05.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MWordFamis: HasRecords, @unchecked Sendable {
    typealias RecordType = MWordFami
    dynamic var records = [MWordFami]()
}

@objcMembers
class MWordFami: NSObject, Codable, @unchecked Sendable {
    dynamic var id = 0
    dynamic var userid = ""
    dynamic var wordid = 0
    dynamic var correct = 0
    dynamic var total = 0

    static func getDataByWord(wordid: Int) async -> [MWordFami] {
        // SQL: SELECT * FROM wordsfami WHERE userid=? AND wordid=?
        let url = "\(CommonApi.urlAPI)wordsfami?filter=userid,eq,\(globalUser.userid)&filter=wordid,eq,\(wordid)"
        return await RestApi.getRecords(MWordFamis.self, url: url)
    }

    private static func update(item: MWordFami) async {
        // SQL: UPDATE wordsfami SET userid=?, wordid=?, WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsfami/\(item.id)"
        print(await RestApi.update(url: url, body: item.toParameters(isSP: false)))
    }

    private static func create(item: MWordFami) async -> Int {
        // SQL: INSERT INTO wordsfami (userid, wordid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)wordsfami"
        let id = Int(await RestApi.create(url: url, body: item.toParameters(isSP: false)))!
        print(id)
        return id
    }

    static func delete(_ id: Int) async {
        // SQL: DELETE wordsfami WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsfami/\(id)"
        print(await RestApi.delete(url: url))
    }

    static func update(wordid: Int, isCorrect: Bool) async -> MWordFami {
        let arr = await getDataByWord(wordid: wordid)
        let item = MWordFami()
        item.userid = globalUser.userid
        item.wordid = wordid
        if arr.isEmpty {
            item.correct = isCorrect ? 1 : 0
            item.total = 1
            print(await create(item: item))
        } else {
            item.id = arr[0].id
            item.correct = arr[0].correct + (isCorrect ? 1 : 0)
            item.total = arr[0].total + 1
            await update(item: item)
        }
        return item
    }
}
