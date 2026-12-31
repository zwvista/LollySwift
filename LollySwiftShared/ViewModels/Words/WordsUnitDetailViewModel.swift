//
//  WordsUnitDetailViewModel.swift
//  LollySwiftMac
//
//  Created by 趙偉 on 2020/07/21.
//  Copyright © 2020 趙偉. All rights reserved.
//

import Foundation

@MainActor
class WordsUnitDetailViewModel: NSObject, ObservableObject {
    var vm: WordsUnitViewModel
    var item: MUnitWord
    var phraseid: Int
    var itemEdit: MUnitWordEdit
    var vmSingle: SingleWordViewModel
    var isAdd: Bool
    @Published var isOKEnabled = false

    init(vm: WordsUnitViewModel, item: MUnitWord, phraseid: Int) {
        self.vm = vm
        self.item = item
        self.phraseid = phraseid
        itemEdit = MUnitWordEdit(x: item)
        isAdd = item.id == 0
        vmSingle = SingleWordViewModel(word: isAdd ? "" : item.word)
        super.init()
        itemEdit.$word.map { !$0.isEmpty }.eraseToAnyPublisher() ~> $isOKEnabled
    }

    func onOK() async {
        itemEdit.save(to: item)
        item.word = vmSettings.autoCorrectInput(text: item.word)
        !isAdd ? await vm.update(item: item) : await vm.create(item: item)
        if phraseid != 0 {
            await MWordPhrase.associate(wordid: item.wordid, phraseid: phraseid)
        }
    }
}
