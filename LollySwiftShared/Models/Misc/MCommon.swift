//
//  MSelectItem.swift
//  LollySwiftiOS
//
//  Created by 趙偉 on 2019/02/28.
//  Copyright © 2019 趙 偉. All rights reserved.
//

import Foundation

@objcMembers
class MSelectItem: NSObject {
    var value = 0
    var label = ""

    override init() {
        super.init()
    }

    init(value: Int, label: String) {
        self.value = value
        self.label = label
        super.init()
    }
}

@objcMembers
class MCodes: HasRecords, @unchecked Sendable {
    typealias RecordType = MCode
    dynamic var records = [MCode]()
}

@objcMembers
class MCode: NSObject, Codable, @unchecked Sendable {
    var code = 0
    var name = ""
    static func getData() async -> [MCode] {
        // SQL: SELECT * FROM codes WHERE kind = 1
        let url = "\(CommonApi.urlAPI)codes?filter=kind,eq,1"
        return await RestApi.getRecords(MCodes.self, url: url)
    }
}

class MSPResult: NSObject, Codable, @unchecked Sendable {
    var new_id: String?
    var result = ""

    override var description: String { try! toJSONString() ?? "" }
}

@objcMembers
class MTransformItem: NSObject {
    dynamic var index = 0
    dynamic var extractor = ""
    dynamic var replacement = ""

    func copy(from x: MTransformItem) {
        index = x.index
        extractor = x.extractor
        replacement = x.replacement
    }
}
