//
//  MTextbook.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/06/09.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

@objcMembers
class MTextbook: NSObject, Codable {
    dynamic var id = 0
    dynamic var langid = 0
    dynamic var textbookname = ""
    dynamic var units = ""
    dynamic var parts = ""
    dynamic var isonline = false

    enum CodingKeys : String, CodingKey {
        case id
        case langid
        case textbookname = "name"
        case units
        case parts
        case isonline
    }

    var arrUnits = [MSelectItem]()
    var arrParts = [MSelectItem]()
    func unitstr(_ unit: Int) -> String {
        arrUnits.first { $0.value == unit }!.label
    }
    func partstr(_ part: Int) -> String {
        arrParts.first { $0.value == part }!.label
    }

    override var description: String { textbookname }

    static func getDataByLang(_ langid: Int, arrUserSettings: [MUserSetting]) -> Single<[MTextbook]> {
        // SQL: SELECT * FROM textbooks WHERE langid=?
        let url = "\(CommonApi.urlAPI)textbooks?filter=langid,eq,\(langid)"
        var o: Single<[MTextbook]> = RestApi.getRecords(url: url)
        o = o.map { $0.filter { row in arrUserSettings.contains { $0.kind == 11 && $0.entityid == row.id } } }
        func f(units: String) -> [String] {
            if let m = units.firstMatch(of: /units,(\d+)/) {
                let n = Int(m.1)!
                return (1...n).map{ String($0) }
            } else if let m = units.firstMatch(of: /pages,(\d+),(\d+)/) {
                let (n1, n2) = (Int(m.1)!, Int(m.2)!)
                let n = (n1 + n2 - 1) / n2
                return (1...n).map { "\($0 * n2 - n2 + 1)~\($0 * n2)" }
            } else if let m = units.firstMatch(of: /custom,(.+)/) {
                return m.1.split(separator: ",").map { String($0) }
            } else {
                return []
            }
        }
        return o.do(onSuccess: { arr in
            arr.forEach { row in
                row.arrUnits = f(units: row.units).enumerated().map { MSelectItem(value: $0.0 + 1, label: $0.1) }
                row.arrParts = row.parts.split(separator: ",").enumerated().map { MSelectItem(value: $0.0 + 1, label: String($0.1)) }
            }
        })
    }

    static func update(item: MTextbook) -> Single<()> {
        // SQL: UPDATE textbooks SET name=?, units=?, parts=? WHERE id=?
        let url = "\(CommonApi.urlAPI)textbooks/\(item.id)"
        return RestApi.update(url: url, body: item.toParameters(isSP: false)).map { print($0) }
    }

    static func create(item: MTextbook) -> Single<Int> {
        // SQL: INSERT INTO textbooks (id, langid, name, units, parts) VALUES (?,?,?,?,?)
        let url = "\(CommonApi.urlAPI)textbooks"
        return RestApi.create(url: url, body: item.toParameters(isSP: false)).map { Int($0)! }.do(onSuccess: { print($0) })
    }
}

class MTextbookEdit {
    let id: String
    let textbookname: BehaviorRelay<String>
    let units: BehaviorRelay<String>
    let parts: BehaviorRelay<String>

    init(x: MTextbook) {
        id = "\(x.id)"
        textbookname = BehaviorRelay(value: x.textbookname)
        units = BehaviorRelay(value: x.units)
        parts = BehaviorRelay(value: x.parts)
    }

    func save(to x: MTextbook) {
        x.textbookname = textbookname.value
        x.units = units.value
        x.parts = parts.value
    }
}
