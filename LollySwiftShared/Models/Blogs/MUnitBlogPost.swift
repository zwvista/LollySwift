//
//  MUnitBlogPost.swift
//  LollySwiftMac
//
//  Created by cho.i on 2022/05/05.
//  Copyright © 2022 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MUnitBlogPost: NSObject, Codable {
    dynamic var id = 0
    dynamic var textbookid = 0
    dynamic var unit = 0
    dynamic var content = ""

    static func getDataByTextbook(_ textbookid: Int, unit: Int) -> Single<MUnitBlogPost?> {
        // SQL: SELECT * FROM unitblogposts WHERE textbookid=? AND unit = ?
        let url = "\(CommonApi.urlAPI)unitblogposts?filter=textbookid,eq,\(textbookid)&filter=unit,eq,\(unit)"
        let o: Single<[MUnitBlogPost]> = RestApi.getRecords(url: url)
        return o.map { $0.isEmpty ? nil : $0[0] }
    }

    private static func create(item: MUnitBlogPost) -> Single<()> {
        let url = "\(CommonApi.urlAPI)unitblogposts"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { print($0) }
     }

    private static func update(item: MUnitBlogPost) -> Single<()> {
        let url = "\(CommonApi.urlAPI)unitblogposts/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
     }

    static func update(_ textbookid: Int, unit: Int, content: String) -> Single<()> {
        MUnitBlogPost.getDataByTextbook(textbookid, unit: unit).flatMap {
            let item = $0 ?? MUnitBlogPost()
            if item.id == 0 {
                item.textbookid = textbookid
                item.unit = unit
            }
            item.content = content
            return item.id == 0 ? create(item: item) : update(item: item)
        }
    }
}
