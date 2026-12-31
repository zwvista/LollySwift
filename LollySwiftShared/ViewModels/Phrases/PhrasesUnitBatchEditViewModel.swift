//
//  PhrasesUnitBatchEditViewModel.swift
//  LollySwiftiOS
//
//  Created by 趙　偉 on 2021/01/06.
//  Copyright © 2021 趙 偉. All rights reserved.
//

import Foundation

@MainActor
class PhrasesUnitBatchEditViewModel: NSObject, ObservableObject {
    var vm: PhrasesUnitViewModel
    @Published var isOKEnabled = false

    @Published var indexUNIT = 0
    var unit: Int { vmSettings.arrUnits[indexUNIT].value }
    @Published var indexPART = 0
    var part: Int { vmSettings.arrParts[indexPART].value }
    @Published var seqnum = ""
    @Published var unitChecked = false
    @Published var partChecked = false
    @Published var seqnumChecked = false

    init(vm: PhrasesUnitViewModel, unit: Int, part: Int) {
        self.vm = vm
        indexUNIT = vmSettings.arrUnits.firstIndex { $0.value == unit }!
        indexPART = vmSettings.arrParts.firstIndex { $0.value == part }!
    }

    func onOK(rows: [Bool]) async {
        for (i, isChecked) in rows.enumerated() {
            guard isChecked else {continue}
            let item = vm.arrPhrasesAll[i]
            if unitChecked || partChecked || seqnumChecked {
                if unitChecked { item.unit = unit }
                if partChecked { item.part = part }
                if seqnumChecked { item.seqnum += Int(seqnum)! }
                await vm.update(item: item)
            }
        }
    }
}
