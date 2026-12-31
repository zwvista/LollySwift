//
//  PhrasesLangViewModel.swift
//  LollySwiftShared
//
//  Created by 趙偉 on 2016/07/08.
//  Copyright © 2016年 趙 偉. All rights reserved.
//

import Foundation
import Then

@MainActor
class PhrasesLangViewModel: PhrasesBaseViewModel {
    @Published var arrPhrasesAll = [MLangPhrase]()
    @Published var arrPhrases = [MLangPhrase]()
    var hasFilter: Bool { !textFilter.isEmpty }

    override init() {
        super.init()

        $arrPhrasesAll.didSet.combineLatest($textFilter.didSet, $scopeFilter.didSet).sink { [unowned self] _ in
            arrPhrases = arrPhrasesAll
            if !textFilter.isEmpty {
                arrPhrases = arrPhrases.filter { (scopeFilter == "Phrase" ? $0.phrase : $0.translation).lowercased().contains(textFilter.lowercased()) }
            }
        } ~ subscriptions
    }

    func reload() async {
        arrPhrasesAll = await MLangPhrase.getDataByLang(vmSettings.selectedTextbook.langid)
    }

    static func update(item: MLangPhrase) async {
        await MLangPhrase.update(item: item)
    }

    static func create(item: MLangPhrase) async {
        item.id = await MLangPhrase.create(item: item)
    }

    static func delete(item: MLangPhrase) async {
        await MLangPhrase.delete(item: item)
    }

    func newLangPhrase() -> MLangPhrase {
        MLangPhrase().then {
            $0.langid = vmSettings.selectedLang.id
        }
    }

    func getPhrases(wordid: Int) async {
        arrPhrasesAll = await MWordPhrase.getPhrasesByWordId(wordid)
    }
}
