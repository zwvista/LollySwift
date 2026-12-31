//
//  MLangBlogGP.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangBlogGP: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var groupid = 0
    dynamic var postid = 0
    dynamic var groupname = ""
    dynamic var title = ""
    dynamic var url = ""

    static func create(item: MLangBlogGP) -> Single<Int> {
        // SQL: INSERT INTO langbloggp (groupid, postid) VALUES (?,?)
        let url = "\(CommonApi.urlAPI)langbloggp"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }

    static func delete(_ id: Int) -> Single<()> {
        // SQL: DELETE langbloggp WHERE id=?
        let url = "\(CommonApi.urlAPI)langbloggp/\(id)"
        return RestApi.delete(url: url).map { print($0) }
    }
}
