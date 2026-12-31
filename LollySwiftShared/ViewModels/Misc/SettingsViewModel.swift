//
//  SettingsViewModel.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2014/11/07.
//  Copyright (c) 2014年 趙 偉. All rights reserved.
//

import Foundation
import RxSwift
import RxRelay
import RxBinding

enum UnitPartToType: Int, CaseIterable, Identifiable {
    case unit
    case part
    case to

    var id: Int { self.rawValue }
}

class SettingsViewModel: NSObject {

    var arrUSMappings = [MUSMapping]()
    var arrUserSettings = [MUserSetting]()
    private func getUSValue(info: MUserSettingInfo) -> String? {
        arrUserSettings.first { $0.id == info.usersettingid }!.value(forKeyPath: "value\(info.valueid)") as? String
    }
    private func setUSValue(info: MUserSettingInfo, value: String) {
        arrUserSettings.first { $0.id == info.usersettingid }!.setValue(value, forKey: "value\(info.valueid)")
    }
    private var info_uslang = MUserSettingInfo()
    private var uslang: Int {
        get { Int(getUSValue(info: info_uslang)!)! }
        set { setUSValue(info: info_uslang, value: String(newValue)) }
    }
    private var info_ustextbook = MUserSettingInfo()
    var ustextbook: Int {
        get { Int(getUSValue(info: info_ustextbook)!)! }
        set { setUSValue(info: info_ustextbook, value: String(newValue)) }
    }
    private var info_usdictreference = MUserSettingInfo()
    var usdictreference: String {
        get { getUSValue(info: info_usdictreference)! }
        set { setUSValue(info: info_usdictreference, value: newValue) }
    }
    private var info_usdictnote = MUserSettingInfo()
    var usdictnote: Int {
        get { Int(getUSValue(info: info_usdictnote) ?? "") ?? 0 }
        set { setUSValue(info: info_usdictnote, value: String(newValue) )}
    }
    private var info_usdictsreference = MUserSettingInfo()
    var usdictsreference: String {
        get { getUSValue(info: info_usdictsreference) ?? "" }
        set { setUSValue(info: info_usdictsreference, value: newValue) }
    }
    private var info_usdicttranslation = MUserSettingInfo()
    var usdicttranslation: Int {
        get { Int(getUSValue(info: info_usdicttranslation) ?? "") ?? 0 }
        set { setUSValue(info: info_usdicttranslation, value: String(newValue)) }
    }
    private var info_usmacvoice = MUserSettingInfo()
    var usmacvoice: Int {
        get { Int(getUSValue(info: info_usmacvoice) ?? "") ?? 0 }
        set { setUSValue(info: info_usmacvoice, value: String(newValue)) }
    }
    private var info_usiosvoice = MUserSettingInfo()
    var usiosvoice: Int {
        get { Int(getUSValue(info: info_usiosvoice) ?? "") ?? 0 }
        set { setUSValue(info: info_usiosvoice, value: String(newValue)) }
    }
    private var info_usunitfrom = MUserSettingInfo()
    var usunitfrom: Int {
        get { Int(getUSValue(info: info_usunitfrom)!)! }
        set { setUSValue(info: info_usunitfrom, value: String(newValue)) }
    }
    var usunitfromstr: String { selectedTextbook.unitstr(usunitfrom) }
    private var info_uspartfrom = MUserSettingInfo()
    var uspartfrom: Int {
        get { Int(getUSValue(info: info_uspartfrom)!)! }
        set { setUSValue(info: info_uspartfrom, value: String(newValue)) }
    }
    var uspartfromstr: String { selectedTextbook.partstr(uspartfrom) }
    private var info_usunitto = MUserSettingInfo()
    var usunitto: Int {
        get { Int(getUSValue(info: info_usunitto)!)! }
        set { setUSValue(info: info_usunitto, value: String(newValue)) }
    }
    var usunittostr: String { selectedTextbook.unitstr(usunitto) }
    private var info_uspartto = MUserSettingInfo()
    var uspartto: Int {
        get { Int(getUSValue(info: info_uspartto)!)! }
        set { setUSValue(info: info_uspartto, value: String(newValue)) }
    }
    var usparttostr: String { selectedTextbook.partstr(uspartto) }
    var usunitpartfrom: Int { usunitfrom * 10 + uspartfrom }
    var usunitpartto: Int { usunitto * 10 + uspartto }
    var isSingleUnitPart: Bool { usunitpartfrom == usunitpartto }
    var isInvalidUnitPart: Bool { usunitpartfrom > usunitpartto }

    var arrLanguages_ = BehaviorRelay(value: [MLanguage]())
    var arrLanguages: [MLanguage] { get { arrLanguages_.value } set { arrLanguages_.accept(newValue) } }
    var selectedLangIndex_ = BehaviorRelay(value: -1)
    var selectedLangIndex: Int { get { selectedLangIndex_.value } set { selectedLangIndex_.accept(newValue) } }
    var selectedLang: MLanguage { arrLanguages.indices ~= selectedLangIndex ? arrLanguages[selectedLangIndex] : MLanguage() }

    var arrMacVoices_ = BehaviorRelay(value: [MVoice]())
    var arrMacVoices: [MVoice] { get { arrMacVoices_.value } set { arrMacVoices_.accept(newValue) } }
    var arriOSVoices_ = BehaviorRelay(value: [MVoice]())
    var arriOSVoices: [MVoice] { get { arriOSVoices_.value } set { arriOSVoices_.accept(newValue) } }
    var selectedMacVoiceIndex_ = BehaviorRelay(value: -1)
    var selectedMacVoiceIndex: Int { get { selectedMacVoiceIndex_.value } set { selectedMacVoiceIndex_.accept(newValue) } }
    var selectedMacVoice: MVoice { arrMacVoices.indices ~= selectedMacVoiceIndex ? arrMacVoices[selectedMacVoiceIndex] : MVoice() }
    var macVoiceName: String { selectedMacVoice.voicename }
    var selectediOSVoiceIndex_ = BehaviorRelay(value: -1)
    var selectediOSVoiceIndex: Int { get { selectediOSVoiceIndex_.value } set { selectediOSVoiceIndex_.accept(newValue) } }
    var selectediOSVoice: MVoice { arriOSVoices.indices ~= selectediOSVoiceIndex ? arriOSVoices[selectediOSVoiceIndex] : MVoice() }

    var arrDictsReference_ = BehaviorRelay(value: [MDictionary]())
    var arrDictsReference: [MDictionary] { get { arrDictsReference_.value } set { arrDictsReference_.accept(newValue) } }
    var selectedDictReferenceIndex_ = BehaviorRelay(value: -1)
    var selectedDictReferenceIndex: Int { get { selectedDictReferenceIndex_.value } set { selectedDictReferenceIndex_.accept(newValue) } }
    var selectedDictReference: MDictionary { arrDictsReference.indices ~= selectedDictReferenceIndex ? arrDictsReference[selectedDictReferenceIndex] : MDictionary() }
    var selectedDictsReferenceIndexes_ = BehaviorRelay(value: [Int]())
    var selectedDictsReferenceIndexes: [Int] { get { selectedDictsReferenceIndexes_.value } set { selectedDictsReferenceIndexes_.accept(newValue) } }
    var selectedDictsReference: [MDictionary] { selectedDictsReferenceIndexes.map { arrDictsReference[$0] } }

    var arrDictsNote_ = BehaviorRelay(value: [MDictionary]())
    var arrDictsNote: [MDictionary] { get { arrDictsNote_.value } set { arrDictsNote_.accept(newValue) } }
    var selectedDictNoteIndex_ = BehaviorRelay(value: -1)
    var selectedDictNoteIndex: Int { get { selectedDictNoteIndex_.value } set { selectedDictNoteIndex_.accept(newValue) } }
    var selectedDictNote: MDictionary { arrDictsNote.indices ~= selectedDictNoteIndex ? arrDictsNote[selectedDictNoteIndex] : MDictionary() }
    var hasDictNote: Bool { selectedDictNote.id != 0 }

    var arrDictsTranslation_ = BehaviorRelay(value: [MDictionary]())
    var arrDictsTranslation: [MDictionary] { get { arrDictsTranslation_.value } set { arrDictsTranslation_.accept(newValue) } }
    var selectedDictTranslationIndex_ = BehaviorRelay(value: -1)
    var selectedDictTranslationIndex: Int { get { selectedDictTranslationIndex_.value } set { selectedDictTranslationIndex_.accept(newValue) } }
    var selectedDictTranslation: MDictionary { arrDictsTranslation.indices ~= selectedDictTranslationIndex ? arrDictsTranslation[selectedDictTranslationIndex] : MDictionary() }
    var hasDictTranslation: Bool { selectedDictTranslation.id != 0 }

    var arrTextbooks_ = BehaviorRelay(value: [MTextbook]())
    var arrTextbooks: [MTextbook] { get { arrTextbooks_.value } set { arrTextbooks_.accept(newValue) } }
    var selectedTextbookIndex_ = BehaviorRelay(value: -1)
    var selectedTextbookIndex: Int { get { selectedTextbookIndex_.value } set { selectedTextbookIndex_.accept(newValue) } }
    var selectedTextbook: MTextbook { arrTextbooks.indices ~= selectedTextbookIndex ? arrTextbooks[selectedTextbookIndex] : MTextbook() }
    static let allBooksTextbookFilter = MSelectItem(value: 0, label: "All Textbooks")
    var arrTextbookFilters = [allBooksTextbookFilter]
    var arrOnlineTextbookFilters = [MSelectItem]()

    var arrUnits: [MSelectItem] { selectedTextbook.arrUnits }
    var unitCount: Int { arrUnits.count }
    var unitsInAll: String { "(\(unitCount) in all)" }
    var arrParts: [MSelectItem] { selectedTextbook.arrParts }
    var partCount: Int { arrParts.count }
    var isSingleUnit: Bool { usunitfrom == usunitto && uspartfrom == 1 && uspartto == partCount }
    var isSinglePart: Bool { partCount == 1 }
    var langinfo: String { "\(selectedLang.langname)" }
    var textbookinfo: String { "\(langinfo) | \(selectedTextbook.textbookname)" }
    var unitpartinfo: String { "\(textbookinfo) | \(usunitfromstr) \(uspartfromstr) ~ \(usunittostr) \(usparttostr)" }
    var blogunitinfo: String { "\(textbookinfo) | \(usunittostr) \(selectedTextbook.arrParts.first!.label) ~ \(usunittostr) \(selectedTextbook.arrParts.last!.label)" }

    var selectedUnitFromIndex_ = BehaviorRelay(value: -1)
    var selectedUnitFromIndex: Int { get { selectedUnitFromIndex_.value } set { selectedUnitFromIndex_.accept(newValue) } }
    var selectedUnitFrom: Int { arrUnits.indices ~= selectedUnitFromIndex ? arrUnits[selectedUnitFromIndex].value : 0 }
    var selectedUnitFromText: String { arrUnits[selectedUnitFromIndex].label }
    var selectedPartFromIndex_ = BehaviorRelay(value: -1)
    var selectedPartFromIndex: Int { get { selectedPartFromIndex_.value } set { selectedPartFromIndex_.accept(newValue) } }
    var selectedPartFrom: Int { arrParts.indices ~= selectedPartFromIndex ? arrParts[selectedPartFromIndex].value : 0 }
    var selectedPartFromText: String { arrParts[selectedPartFromIndex].label }
    var selectedUnitToIndex_ = BehaviorRelay(value: -1)
    var selectedUnitToIndex: Int { get { selectedUnitToIndex_.value } set { selectedUnitToIndex_.accept(newValue) } }
    var selectedUnitTo: Int { arrUnits.indices ~= selectedUnitToIndex ? arrUnits[selectedUnitToIndex].value : 0 }
    var selectedUnitToText: String { arrUnits[selectedUnitToIndex].label }
    var selectedPartToIndex_ = BehaviorRelay(value: -1)
    var selectedPartToIndex: Int { get { selectedPartToIndex_.value } set { selectedPartToIndex_.accept(newValue) } }
    var selectedPartTo: Int { arrParts.indices ~= selectedPartToIndex ? arrParts[selectedPartToIndex].value : 0 }
    var selectedPartToText: String { arrParts[selectedPartToIndex].label }

    var toType_ = BehaviorRelay(value: UnitPartToType.to.rawValue)
    var toType: UnitPartToType {
        get { UnitPartToType(rawValue: toType_.value)! }
        set { toType_.accept(newValue.rawValue) }
    }

    var toTypeMovable: Bool { toType == .to }
    var toTypeTitle = BehaviorRelay(value: "")
    var unitToEnabled = BehaviorRelay(value: false)
    var partToEnabled = BehaviorRelay(value: false)
    var previousEnabled = BehaviorRelay(value: false)
    var nextEnabled = BehaviorRelay(value: false)
    var previousTitle = BehaviorRelay(value: "")
    var nextTitle = BehaviorRelay(value: "")
    var partFromEnabled = BehaviorRelay(value: false)

    static let arrToTypes = ["Unit", "Part", "To"]
    static let arrScopeWordFilters = ["Word", "Note"]
    static let arrScopePhraseFilters = ["Phrase", "Translation"]
    static let arrScopePatternFilters = ["Pattern", "Tags"]
    static let reviewModes = ["Review(Auto)", "Review(Manual)", "Test", "Textbook"]

    var arrAutoCorrect = [MAutoCorrect]()
    var arrDictTypes = [MCode]()
    var initialized = BehaviorRelay(value: false)

    override init() {
        super.init()

        func onChange(_ source: BehaviorRelay<Int>, _ selector: @escaping (Int) throws -> Single<()>) {
            source.distinctUntilChanged().filter { $0 != -1 }.flatMap(selector).subscribe() ~ rx.disposeBag
        }

        onChange(selectedLangIndex_) { [unowned self] n in
//            print("selectedLangIndex=\(n)")
            let newVal = selectedLang.id
            let dirty = uslang != newVal
            uslang = newVal
            toType = .to
            selectedDictReferenceIndex = -1
            selectedDictNoteIndex = -1
            selectedDictTranslationIndex = -1
            selectedTextbookIndex = -1
            selectedMacVoiceIndex = -1
            selectediOSVoiceIndex = -1
            info_ustextbook = getUSInfo(name: MUSMapping.name_ustextbook)
            info_usdictreference = getUSInfo(name: MUSMapping.name_usdictreference)
            info_usdictnote = getUSInfo(name: MUSMapping.name_usdictnote)
            info_usdictsreference = getUSInfo(name: MUSMapping.name_usdictsreference)
            info_usdicttranslation = getUSInfo(name: MUSMapping.name_usdicttranslation)
            info_usmacvoice = getUSInfo(name: MUSMapping.name_usmacvoice)
            info_usiosvoice = getUSInfo(name: MUSMapping.name_usiosvoice)
            arrTextbookFilters = [SettingsViewModel.allBooksTextbookFilter]
            arrOnlineTextbookFilters = [SettingsViewModel.allBooksTextbookFilter]
            return Single.zip(MDictionary.getDictsReferenceByLang(uslang),
                              MDictionary.getDictsNoteByLang(uslang),
                              MDictionary.getDictsTranslationByLang(uslang),
                              MTextbook.getDataByLang(uslang, arrUserSettings: arrUserSettings),
                              MAutoCorrect.getDataByLang(uslang),
                              MVoice.getDataByLang(uslang))
                .flatMap { [unowned self] result in
                    arrDictsReference = result.0
                    selectedDictsReferenceIndexes = usdictsreference.split(separator: ",").compactMap { id in arrDictsReference.firstIndex { String($0.dictid) == id } }
                    arrDictsNote = result.1
                    arrDictsTranslation = result.2
                    arrTextbooks = result.3
                    arrAutoCorrect = result.4
                    let arrVoices = result.5
                    arrMacVoices = arrVoices.filter { $0.voicetypeid == 2 }
                    if arrMacVoices.isEmpty { arrMacVoices.append(MVoice()) }
                    arriOSVoices = arrVoices.filter { $0.voicetypeid == 3 }
                    if arriOSVoices.isEmpty { arriOSVoices.append(MVoice()) }
                    selectedMacVoiceIndex = arrMacVoices.firstIndex { $0.id == usmacvoice } ?? 0
                    selectediOSVoiceIndex = arriOSVoices.firstIndex { $0.id == usiosvoice } ?? 0
                    selectedDictReferenceIndex = arrDictsReference.firstIndex { String($0.dictid) == usdictreference } ?? 0
                    if arrDictsNote.isEmpty { arrDictsNote.append(MDictionary()) }
                    selectedDictNoteIndex = arrDictsNote.firstIndex { $0.dictid == usdictnote } ?? 0
                    if arrDictsTranslation.isEmpty { arrDictsTranslation.append(MDictionary()) }
                    selectedDictTranslationIndex = arrDictsTranslation.firstIndex { $0.dictid == usdicttranslation } ?? 0
                    selectedTextbookIndex = arrTextbooks.firstIndex { $0.id == ustextbook } ?? 0
                    arrTextbookFilters.append(contentsOf: arrTextbooks.map { MSelectItem(value: $0.id, label: $0.textbookname) })
                    arrOnlineTextbookFilters.append(contentsOf: arrTextbooks.filter { $0.isonline }.map { MSelectItem(value: $0.id, label: $0.textbookname) })
                    return !dirty ? Single.just(()) : MUserSetting.update(info: info_uslang, intValue: uslang)
                }
        }

        onChange(selectedMacVoiceIndex_) { [unowned self] n in
//            print("selectedMacVoiceIndex=\(n)")
            let newVal = selectedMacVoice.id
            let dirty = usmacvoice != newVal
            usmacvoice = newVal
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_usmacvoice, intValue: usmacvoice)
        }

        onChange(selectediOSVoiceIndex_) { [unowned self] n in
//            print("selectediOSVoiceIndex=\(n)")
            let newVal = selectediOSVoice.id
            let dirty = usiosvoice != newVal
            usiosvoice = newVal
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_usiosvoice, intValue: usiosvoice)
        }

        onChange(selectedDictReferenceIndex_) { [unowned self] n in
//            print("selectedDictReferenceIndex=\(n)")
            let newVal = String(selectedDictReference.dictid)
            let dirty = usdictreference != newVal
            usdictreference = newVal
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_usdictreference, stringValue: usdictreference)
        }

        onChange(selectedDictNoteIndex_) { [unowned self] n in
//            print("selectedDictNoteIndex=\(n)")
            let newVal = selectedDictNote.dictid
            let dirty = usdictnote != newVal
            usdictnote = newVal
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_usdictnote, intValue: usdictnote)
        }

        onChange(selectedDictTranslationIndex_) { [unowned self] n in
//            print("selectedDictTranslationIndex=\(n)")
            let newVal = selectedDictTranslation.dictid
            let dirty = usdicttranslation != newVal
            usdicttranslation = newVal
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_usdicttranslation, intValue: usdicttranslation)
        }

        onChange(selectedTextbookIndex_) { [unowned self] n in
//            print("selectedTextbookIndex=\(n)")
            let newVal = selectedTextbook.id
            let dirty = ustextbook != newVal
            ustextbook = newVal
            selectedUnitFromIndex = -1
            selectedPartFromIndex = -1
            selectedUnitToIndex = -1
            selectedPartToIndex = -1
            info_usunitfrom = getUSInfo(name: MUSMapping.name_usunitfrom)
            info_uspartfrom = getUSInfo(name: MUSMapping.name_uspartfrom)
            info_usunitto = getUSInfo(name: MUSMapping.name_usunitto)
            info_uspartto = getUSInfo(name: MUSMapping.name_uspartto)
            selectedUnitFromIndex = arrUnits.firstIndex { $0.value == usunitfrom } ?? 0
            selectedPartFromIndex = arrParts.firstIndex { $0.value == uspartfrom } ?? 0
            selectedUnitToIndex = arrUnits.firstIndex { $0.value == usunitto } ?? 0
            selectedPartToIndex = arrParts.firstIndex { $0.value == uspartto } ?? 0
            toType = isSingleUnit ? .unit : isSingleUnitPart ? .part : .to
            initialized.accept(true)
            return !dirty ? Single.just(()) : MUserSetting.update(info: info_ustextbook, intValue: ustextbook)
        }

        onChange(selectedUnitFromIndex_) { [unowned self] n in
//            print("selectedUnitFromIndex=\(n)")
            return doUpdateUnitFrom(v: selectedUnitFrom).flatMap { [unowned self] in
                toType == .unit ? doUpdateSingleUnit() :
                toType == .part || isInvalidUnitPart ? doUpdateUnitPartTo() :
                Single.just(())
            }
        }

        onChange(selectedPartFromIndex_) { [unowned self] n in
//            print("selectedPartFromIndex=\(n)")
            return doUpdatePartFrom(v: selectedPartFrom).flatMap { [unowned self] in
                toType == .part || isInvalidUnitPart ? doUpdateUnitPartTo() : Single.just(())
            }
        }

        onChange(selectedUnitToIndex_) { [unowned self] n in
//            print("selectedUnitToIndex=\(n)")
            return doUpdateUnitTo(v: selectedUnitTo).flatMap { [unowned self] in
                isInvalidUnitPart ? doUpdateUnitPartFrom() : Single.just(())
            }
        }

        onChange(selectedPartToIndex_) { [unowned self] n in
//            print("selectedPartToIndex=\(n)")
            return doUpdatePartTo(v: selectedPartTo).flatMap { [unowned self] in
                isInvalidUnitPart ? doUpdateUnitPartFrom() : Single.just(())
            }
        }

        toType_.distinctUntilChanged().flatMap { [unowned self] n in
//            print("toType=\(toType)")
            toTypeTitle.accept(SettingsViewModel.arrToTypes[toType_.value])
            let b = toType == .to
            unitToEnabled.accept(b)
            partToEnabled.accept(b && !isSinglePart)
            previousEnabled.accept(!b)
            nextEnabled.accept(!b)
            let b2 = toType != .unit
            let t = !b2 ? "Unit" : "Part"
            previousTitle.accept("Previous " + t)
            nextTitle.accept("Next " + t)
            partFromEnabled.accept(b2 && !isSinglePart)
            return toType == .unit ? doUpdateSingleUnit() :
            toType == .part ? doUpdateUnitPartTo() : Single.just(())
        }.subscribe() ~ rx.disposeBag
    }

    private func getUSInfo(name: String) -> MUserSettingInfo {
        let o = arrUSMappings.first { $0.name == name }!
        let entityid = o.entityid != -1 ? o.entityid :
            o.level == 1 ? selectedLang.id :
            o.level == 2 ? selectedTextbook.id :
            0
        let o2 = arrUserSettings.first { $0.kind == o.kind && $0.entityid == entityid }!
        return MUserSettingInfo(usersettingid: o2.id, valueid: o.valueid)
    }

    @MainActor func getData() -> Single<()> {
        selectedLangIndex = -1
        return Single.zip(MLanguage.getData(),
                          MUSMapping.getData(),
                          MUserSetting.getData(),
                          MCode.getData())
            .map { [unowned self] result in
                arrLanguages = result.0
                arrUSMappings = result.1
                arrUserSettings = result.2
                arrDictTypes = result.3
                info_uslang = getUSInfo(name: MUSMapping.name_uslang)
                selectedLangIndex = arrLanguages.firstIndex { $0.id == uslang } ?? 0
            }
    }

    func updateDictsReference() -> Single<()> {
        let newVal = selectedDictsReference.map { String($0.dictid) }.joined(separator: ",")
        let dirty = usdictsreference != newVal
        usdictsreference = newVal
        return !dirty ? Single.just(()) : MUserSetting.update(info: info_usdictsreference, stringValue: usdictsreference)
    }

    func autoCorrectInput(text: String) -> String {
        MAutoCorrect.autoCorrect(text: text, arrAutoCorrect: arrAutoCorrect, colFunc1: \.input, colFunc2: \.extended)
    }

    func toggleToType(part: Int) -> Single<()> {
        switch toType {
        case .unit:
            toType = .part
            return Single.zip(doUpdatePartFrom(v: part), doUpdateUnitPartTo()).map { _ in }
        case .part:
            toType = .unit
            return doUpdateSingleUnit()
        default:
            return Single.just(())
        }
    }

    func previousUnitPart() -> Single<()> {
        if toType == .unit {
            let n = selectedUnitFrom
            if n > 1 {
                return Single.zip(doUpdateUnitFrom(v: n - 1), doUpdateUnitTo(v: n - 1)).map { _ in }
            } else {
                return Single.just(())
            }
        } else if selectedPartFrom > 1 {
            return Single.zip(doUpdatePartFrom(v: selectedPartFrom - 1), doUpdateUnitPartTo()).map { _ in }
        } else if selectedUnitFrom > 1 {
            return Single.zip(doUpdateUnitFrom(v: selectedUnitFrom - 1), doUpdatePartFrom(v: partCount), doUpdateUnitPartTo()).map { _ in }
        } else {
            return Single.just(())
        }
    }

    func nextUnitPart() -> Single<()> {
        if toType == .unit {
            let n = selectedUnitFrom
            if n < unitCount {
                return Single.zip(doUpdateUnitFrom(v: n + 1), doUpdateUnitTo(v: n + 1)).map { _ in }
            } else {
                return Single.just(())
            }
        } else if selectedPartFrom < partCount {
            return Single.zip(doUpdatePartFrom(v: selectedPartFrom + 1), doUpdateUnitPartTo()).map { _ in }
        } else if selectedUnitFrom < unitCount {
            return Single.zip(doUpdateUnitFrom(v: selectedUnitFrom + 1), doUpdatePartFrom(v: 1), doUpdateUnitPartTo()).map { _ in }
        } else {
            return Single.just(())
        }
    }

    private func doUpdateUnitPartFrom() -> Single<()> {
        Single.zip(doUpdateUnitFrom(v: usunitto), doUpdatePartFrom(v: uspartto)).map { _ in }
    }

    private func doUpdateUnitPartTo() -> Single<()> {
        Single.zip(doUpdateUnitTo(v: usunitfrom), doUpdatePartTo(v: uspartfrom)).map { _ in }
    }

    private func doUpdateSingleUnit() -> Single<()> {
        Single.zip(doUpdateUnitTo(v: usunitfrom), doUpdatePartFrom(v: 1), doUpdatePartTo(v: partCount)).map { _ in }
    }

    private func doUpdateUnitFrom(v: Int) -> Single<()> {
        let dirty = usunitfrom != v
        if !dirty { return Single.just(()) }
        usunitfrom = v
        selectedUnitFromIndex = arrUnits.firstIndex { $0.value == v } ?? 0
        return MUserSetting.update(info: info_usunitfrom, intValue: usunitfrom)
    }

    private func doUpdatePartFrom(v: Int) -> Single<()> {
        let dirty = uspartfrom != v
        if !dirty { return Single.just(()) }
        uspartfrom = v
        selectedPartFromIndex = arrParts.firstIndex { $0.value == v } ?? 0
        return MUserSetting.update(info: info_uspartfrom, intValue: uspartfrom)
    }

    private func doUpdateUnitTo(v: Int) -> Single<()> {
        let dirty = usunitto != v
        if !dirty { return Single.just(()) }
        usunitto = v
        selectedUnitToIndex = arrUnits.firstIndex { $0.value == v } ?? 0
        return MUserSetting.update(info: info_usunitto, intValue: usunitto)
    }

    private func doUpdatePartTo(v: Int) -> Single<()> {
        let dirty = uspartto != v
        if !dirty { return Single.just(()) }
        uspartto = v
        selectedPartToIndex = arrParts.firstIndex { $0.value == v } ?? 0
        return MUserSetting.update(info: info_uspartto, intValue: uspartto)
    }

    static let zeroNote = "O"
    func getNote(word: String) -> Single<String> {
        guard hasDictNote else { return Single.just("") }
        let url = selectedDictNote.urlString(word: word, arrAutoCorrect: arrAutoCorrect)
        return RestApi.getHtml(url: url).map { [unowned self] html in
            print(html)
            return CommonApi.extractText(from: html, transform: selectedDictNote.transform, template: "") { text,_ in text }
        }
    }

    func getNotes(wordCount: Int, isNoteEmpty: @escaping (Int) -> Bool, getOne: @escaping (Int) -> Void, allComplete: @escaping () -> Void) -> Disposable {
        guard hasDictNote else { return Observable<Any>.empty().subscribe() }
        var i = 0
        var subscription: Disposable?
        subscription = Observable<Int>.interval(.milliseconds(selectedDictNote.wait), scheduler: MainScheduler.instance).subscribe { _ in
                while i < wordCount && !isNoteEmpty(i) {
                    i += 1
                }
                if i > wordCount {
                    allComplete()
                    subscription?.dispose()
                } else {
                    if i < wordCount {
                        getOne(i)
                    }
                    // wait for the last one to finish
                    i += 1
                }
            }
        return subscription!
    }

    func clearNotes(wordCount: Int, isNoteEmpty: @escaping (Int) -> Bool, getOne: @escaping (Int) -> Single<()>) -> Single<()> {
        var i = 0
        var o = Single.just(())
        while i < wordCount {
            while i < wordCount && !isNoteEmpty(i) {
                i += 1
            }
            if i < wordCount {
                let j = i
                o = o.flatMap { getOne(j) }
            }
            i += 1
        }
        return o
    }

    func getBlogContent(unit: Int) -> Single<String> {
        MUnitBlogPost.getDataByTextbook(selectedTextbook.id, unit: unit).map {
            $0?.content ?? ""
        }
    }
    func getBlogContent() -> Single<String> {
        getBlogContent(unit: selectedUnitTo)
    }
    func saveBlogContent(content: String) -> Single<()> {
        MUnitBlogPost.update(selectedTextbook.id, unit: selectedUnitTo, content: content)
    }
}
