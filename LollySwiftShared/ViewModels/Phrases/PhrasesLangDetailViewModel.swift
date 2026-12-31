//
//  PhrasesLangDetailViewModel.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2020/07/21.
//  Copyright © 2020 趙偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay
import RxBinding

class PhrasesLangDetailViewModel: NSObject {
    var vm: PhrasesLangViewModel
    var item: MLangPhrase
    var itemEdit: MLangPhraseEdit
    var vmSingle: SinglePhraseViewModel
    var isAdd: Bool
    let isOKEnabled = BehaviorRelay(value: false)

    init(vm: PhrasesLangViewModel, item: MLangPhrase) {
        self.vm = vm
        self.item = item
        itemEdit = MLangPhraseEdit(x: item)
        isAdd = item.id == 0
        vmSingle = SinglePhraseViewModel(phrase: isAdd ? "" : item.phrase)
        super.init()
        _ = itemEdit.phrase.map { !$0.isEmpty } ~> isOKEnabled
    }

    func onOK() -> Single<()> {
        itemEdit.save(to: item)
        item.phrase = vmSettings.autoCorrectInput(text: item.phrase)
        if isAdd {
            vm.arrPhrasesAll.append(item)
            return PhrasesLangViewModel.create(item: item)
        } else {
            return PhrasesLangViewModel.update(item: item)
        }
    }
}
