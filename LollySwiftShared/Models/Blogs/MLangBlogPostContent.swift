//
//  MLangBlogPost.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2023/02/15.
//  Copyright © 2023 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MLangBlogPostContent: NSObject, Codable {
    dynamic var id = 0
    dynamic var title = ""
    dynamic var content: String? = ""

    static func getDataById(_ id: Int) -> Single<MLangBlogPostContent?> {
        // SQL: SELECT * FROM langblogposts WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts?filter=id,eq,\(id)"
        let o: Single<[MLangBlogPostContent]> = RestApi.getRecords(url: url)
        return o.map { arr in
            arr.isEmpty ? nil : arr[0]
        }
    }

    static func update(item: MLangBlogPostContent) -> Single<()> {
        // SQL: UPDATE langblogposts SET content=? WHERE id=?
        let url = "\(CommonApi.urlAPI)langblogposts/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }
}
