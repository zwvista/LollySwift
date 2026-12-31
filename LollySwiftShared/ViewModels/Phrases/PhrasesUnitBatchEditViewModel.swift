//
//  PhrasesUnitBatchEditViewModel.swift
//  LollySwiftiOS
//
//  Created by 趙　偉 on 2021/01/06.
//  Copyright © 2021 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay

class PhrasesUnitBatchEditViewModel: NSObject {
    var vm: PhrasesUnitViewModel
    let isOKEnabled = BehaviorRelay(value: false)

    let indexUNIT = BehaviorRelay(value: 0)
    var unit: Int { vmSettings.arrUnits[indexUNIT.value].value }
    let indexPART = BehaviorRelay(value: 0)
    var part: Int { vmSettings.arrParts[indexPART.value].value }
    let seqnum = BehaviorRelay(value: "")
    let unitChecked = BehaviorRelay(value: false)
    let partChecked = BehaviorRelay(value: false)
    let seqnumChecked = BehaviorRelay(value: false)

    init(vm: PhrasesUnitViewModel, unit: Int, part: Int) {
        self.vm = vm
        indexUNIT.accept(vmSettings.arrUnits.firstIndex { $0.value == unit }!)
        indexPART.accept(vmSettings.arrParts.firstIndex { $0.value == part }!)
    }

    func onOK(rows: [Bool]) -> Single<()> {
        var o = Single.just(())
        for (i, isChecked) in rows.enumerated() {
            guard isChecked else {continue}
            let item = vm.arrPhrasesAll[i]
            if unitChecked.value || partChecked.value || seqnumChecked.value {
                if unitChecked.value { item.unit = unit }
                if partChecked.value { item.part = part }
                if seqnumChecked.value { item.seqnum += Int(seqnum.value)! }
                o = o.flatMap { [unowned self] in vm.update(item: item) }
            }
        }
        return o
    }
}
