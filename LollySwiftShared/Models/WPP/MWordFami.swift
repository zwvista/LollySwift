//
//  MWordFami.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/05.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift

@objcMembers
class MWordFami: NSObject, Codable {
    dynamic var id = 0
    dynamic var userid = ""
    dynamic var wordid = 0
    dynamic var correct = 0
    dynamic var total = 0

    static func getDataByWord(wordid: Int) -> Single<[MWordFami]> {
        // SQL: SELECT * FROM wordsfami WHERE userid=? AND wordid=?
        let url = "\(CommonApi.urlAPI)wordsfami?filter=userid,eq,\(globalUser.userid)&filter=wordid,eq,\(wordid)"
        return RestApi.getRecords(url: url)
    }

    private static func update(item: MWordFami) -> Single<()> {
        // SQL: UPDATE wordsfami SET userid=?, wordid=?, WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsfami/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    private static func create(item: MWordFami) -> Single<Int> {
        // SQL: INSERT INTO wordsfami (userid, wordid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)wordsfami"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }

    static func delete(_ id: Int) -> Single<()> {
        // SQL: DELETE wordsfami WHERE id=?
        let url = "\(CommonApi.urlAPI)wordsfami/\(id)"
        return RestApi.delete(url: url).map { print($0) }
    }

    static func update(wordid: Int, isCorrect: Bool) -> Single<MWordFami> {
        return getDataByWord(wordid: wordid).flatMap { arr in
            let item = MWordFami()
            item.userid = globalUser.userid
            item.wordid = wordid
            if arr.isEmpty {
                item.correct = isCorrect ? 1 : 0
                item.total = 1
                return create(item: item).map { print($0); return item }
            } else {
                item.id = arr[0].id
                item.correct = arr[0].correct + (isCorrect ? 1 : 0)
                item.total = arr[0].total + 1
                return update(item: item).map { item }
            }
        }
    }
}
