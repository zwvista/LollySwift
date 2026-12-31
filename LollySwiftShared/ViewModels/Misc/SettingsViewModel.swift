//
//  SettingsViewModel.swift
//  LollySwiftShared
//
//  Created by zhaowei on 2014/11/07.
//  Copyright (c) 2014年 趙 偉. All rights reserved.
//

import Foundation
import Combine

enum UnitPartToType: Int, CaseIterable, Identifiable {
    case unit
    case part
    case to

    var id: Int { self.rawValue }
}

@MainActor
class SettingsViewModel: NSObject, ObservableObject {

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

    @Published var arrLanguages = [MLanguage]()
    @Published var selectedLangIndex = -1
    var selectedLang: MLanguage { arrLanguages.indices ~= selectedLangIndex ? arrLanguages[selectedLangIndex] : MLanguage() }

    @Published var arrMacVoices = [MVoice]()
    @Published var arriOSVoices = [MVoice]()
    @Published var selectedMacVoiceIndex = -1
    var selectedMacVoice: MVoice { arrMacVoices.indices ~= selectedMacVoiceIndex ? arrMacVoices[selectedMacVoiceIndex] : MVoice() }
    var macVoiceName: String { selectedMacVoice.voicename }
    @Published var selectediOSVoiceIndex = -1
    var selectediOSVoice: MVoice { arriOSVoices.indices ~= selectediOSVoiceIndex ? arriOSVoices[selectediOSVoiceIndex] : MVoice() }

    @Published var arrDictsReference = [MDictionary]()
    @Published var selectedDictReferenceIndex = -1
    var selectedDictReference: MDictionary { arrDictsReference.indices ~= selectedDictReferenceIndex ? arrDictsReference[selectedDictReferenceIndex] : MDictionary() }
    @Published var selectedDictsReferenceIndexes = [Int]()
    var selectedDictsReference: [MDictionary] { selectedDictsReferenceIndexes.map { arrDictsReference[$0] } }

    @Published var arrDictsNote = [MDictionary]()
    @Published var selectedDictNoteIndex = -1
    var selectedDictNote: MDictionary { arrDictsNote.indices ~= selectedDictNoteIndex ? arrDictsNote[selectedDictNoteIndex] : MDictionary() }
    var hasDictNote: Bool { selectedDictNote.id != 0 }

    @Published var arrDictsTranslation = [MDictionary]()
    @Published var selectedDictTranslationIndex = -1
    var selectedDictTranslation: MDictionary { arrDictsTranslation.indices ~= selectedDictTranslationIndex ? arrDictsTranslation[selectedDictTranslationIndex] : MDictionary() }
    var hasDictTranslation: Bool { selectedDictTranslation.id != 0 }

    @Published var arrTextbooks = [MTextbook]()
    @Published var selectedTextbookIndex = -1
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

    @Published var selectedUnitFromIndex = -1
    var selectedUnitFrom: Int { arrUnits.indices ~= selectedUnitFromIndex ? arrUnits[selectedUnitFromIndex].value : 0 }
    var selectedUnitFromText: String { arrUnits[selectedUnitFromIndex].label }
    @Published var selectedPartFromIndex = -1
    var selectedPartFrom: Int { arrParts.indices ~= selectedPartFromIndex ? arrParts[selectedPartFromIndex].value : 0 }
    var selectedPartFromText: String { arrParts[selectedPartFromIndex].label }
    @Published var selectedUnitToIndex = -1
    var selectedUnitTo: Int { arrUnits.indices ~= selectedUnitToIndex ? arrUnits[selectedUnitToIndex].value : 0 }
    var selectedUnitToText: String { arrUnits[selectedUnitToIndex].label }
    @Published var selectedPartToIndex = -1
    var selectedPartTo: Int { arrParts.indices ~= selectedPartToIndex ? arrParts[selectedPartToIndex].value : 0 }
    var selectedPartToText: String { arrParts[selectedPartToIndex].label }

    @Published var toType_ = UnitPartToType.to.rawValue
    var toType: UnitPartToType {
        get { UnitPartToType(rawValue: toType_)! }
        set { toType_ = newValue.rawValue }
    }

    var toTypeMovable: Bool { toType == .to }
    @Published var toTypeTitle = ""
    @Published var unitToEnabled = false
    @Published var partToEnabled = false
    @Published var previousEnabled = false
    @Published var nextEnabled = false
    @Published var previousTitle = ""
    @Published var nextTitle = ""
    @Published var partFromEnabled = false

    nonisolated static let arrToTypes = ["Unit", "Part", "To"]
    nonisolated static let arrScopeWordFilters = ["Word", "Note"]
    nonisolated static let arrScopePhraseFilters = ["Phrase", "Translation"]
    nonisolated static let arrScopePatternFilters = ["Pattern", "Tags"]
    nonisolated static let reviewModes = ["Review(Auto)", "Review(Manual)", "Test", "Textbook"]

    var arrAutoCorrect = [MAutoCorrect]()
    var arrDictTypes = [MCode]()
    @Published var initialized = false
    var subscriptions = Set<AnyCancellable>()

    override init() {
        super.init()

        func onChange(_ source: Published<Int>.Publisher, _ selector: @escaping (Int) async -> Void) {
            source.didSet.removeDuplicates()
                .filter { $0 != -1 }
                .sink { n in Task { await selector(n) } }
                ~ subscriptions
        }

        onChange($selectedLangIndex) { [unowned self] n in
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
            let uslang = uslang
            let arrUserSettings = arrUserSettings
            async let res1 = MDictionary.getDictsReferenceByLang(uslang)
            async let res2 = MDictionary.getDictsNoteByLang(uslang)
            async let res3 = MDictionary.getDictsTranslationByLang(uslang)
            async let res4 = MTextbook.getDataByLang(uslang, arrUserSettings: arrUserSettings)
            async let res5 = MAutoCorrect.getDataByLang(uslang)
            async let res6 = MVoice.getDataByLang(uslang)
            let arrVoices: [MVoice]
            (arrDictsReference, arrDictsNote, arrDictsTranslation, arrTextbooks, arrAutoCorrect, arrVoices) = await (res1, res2, res3, res4, res5, res6)
            selectedDictsReferenceIndexes = usdictsreference.split(separator: ",").compactMap { id in arrDictsReference.firstIndex { String($0.dictid) == id } }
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
            if dirty {
                await MUserSetting.update(info: info_uslang, intValue: uslang)
            }
        }

        onChange($selectedMacVoiceIndex) { [unowned self] n in
//            print("selectedMacVoiceIndex=\(n)")
            let newVal = selectedMacVoice.id
            if usmacvoice != newVal {
                usmacvoice = newVal
                await MUserSetting.update(info: info_usmacvoice, intValue: usmacvoice)
            }
        }

        onChange($selectediOSVoiceIndex) { [unowned self] n in
//            print("selectediOSVoiceIndex=\(n)")
            let newVal = selectediOSVoice.id
            if usiosvoice != newVal {
                usiosvoice = newVal
                await MUserSetting.update(info: info_usiosvoice, intValue: usiosvoice)
            }
        }

        onChange($selectedDictReferenceIndex) { [unowned self] n in
//            print("selectedDictReferenceIndex=\(n)")
            let newVal = String(selectedDictReference.dictid)
            if usdictreference != newVal {
                usdictreference = newVal
                await MUserSetting.update(info: info_usdictreference, stringValue: usdictreference)
            }
        }

        onChange($selectedDictNoteIndex) { [unowned self] n in
//            print("selectedDictNoteIndex=\(n)")
            let newVal = selectedDictNote.dictid
            if usdictnote != newVal {
                usdictnote = newVal
                await MUserSetting.update(info: info_usdictnote, intValue: usdictnote)
            }
        }

        onChange($selectedDictTranslationIndex) { [unowned self] n in
//            print("selectedDictTranslationIndex=\(n)")
            let newVal = selectedDictTranslation.dictid
            if usdicttranslation != newVal {
                usdicttranslation = newVal
                await MUserSetting.update(info: info_usdicttranslation, intValue: usdicttranslation)
            }
        }

        onChange($selectedTextbookIndex) { [unowned self] n in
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
            initialized = true
            if dirty {
                await MUserSetting.update(info: info_ustextbook, intValue: ustextbook)
            }
        }

        onChange($selectedUnitFromIndex) { [unowned self] n in
//            print("selectedUnitFromIndex=\(n)")
            await doUpdateUnitFrom(v: selectedUnitFrom)
            if toType == .unit {
                await doUpdateSingleUnit()
            } else if toType == .part || isInvalidUnitPart {
                await doUpdateUnitPartTo()
            }
        }

        onChange($selectedPartFromIndex) { [unowned self] n in
//            print("selectedPartFromIndex=\(n)")
            await doUpdatePartFrom(v: selectedPartFrom)
            if toType == .part || isInvalidUnitPart {
                await doUpdateUnitPartTo()
            }
        }

        onChange($selectedUnitToIndex) { [unowned self] n in
//            print("selectedUnitToIndex=\(n)")
            await doUpdateUnitTo(v: selectedUnitTo)
            if isInvalidUnitPart {
                await doUpdateUnitPartFrom()
            }
        }

        onChange($selectedPartToIndex) { [unowned self] n in
//            print("selectedPartToIndex=\(n)")
            await doUpdatePartTo(v: selectedPartTo)
            if isInvalidUnitPart {
                await doUpdateUnitPartFrom()
            }
        }

        $toType_.removeDuplicates()
            .sink { [unowned self] _ in
                Task {
//                    print("toType=\(toType)")
                    toTypeTitle = SettingsViewModel.arrToTypes[toType.rawValue]
                    let b = toType == .to
                    unitToEnabled = b
                    partToEnabled = b && !isSinglePart
                    previousEnabled = !b
                    nextEnabled = !b
                    let b2 = toType != .unit
                    let t = !b2 ? "Unit" : "Part"
                    previousTitle = "Previous " + t
                    nextTitle = "Next " + t
                    partFromEnabled = b2 && !isSinglePart
                    if toType == .unit {
                        await doUpdateSingleUnit()
                    } else if toType == .part {
                        await doUpdateUnitPartTo()
                    }
                }
            } ~ subscriptions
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

    func getData() async {
        selectedLangIndex = -1
        async let res1 = MLanguage.getData()
        async let res2 = MUSMapping.getData()
        async let res3 = MUserSetting.getData()
        async let res4 = MCode.getData()
        (arrLanguages, arrUSMappings, arrUserSettings, arrDictTypes) = await (res1, res2, res3, res4)
        info_uslang = getUSInfo(name: MUSMapping.name_uslang)
        selectedLangIndex = arrLanguages.firstIndex { [unowned self] in $0.id == uslang } ?? 0
    }

    func updateDictsReference() async {
        let newVal = selectedDictsReference.map { String($0.dictid) }.joined(separator: ",")
        if usdictsreference != newVal {
            usdictsreference = newVal
            await MUserSetting.update(info: info_usdictsreference, stringValue: usdictsreference)
        }
    }

    func autoCorrectInput(text: String) -> String {
        MAutoCorrect.autoCorrect(text: text, arrAutoCorrect: arrAutoCorrect, colFunc1: \.input, colFunc2: \.extended)
    }

    func toggleToType(part: Int) async {
        switch toType {
        case .unit:
            toType = .part
            await withTaskGroup(of: Void.self) {
                $0.addTask { [unowned self] in await doUpdatePartFrom(v: part) }
                $0.addTask { [unowned self] in await doUpdateUnitPartTo() }
            }
        case .part:
            toType = .unit
            await doUpdateSingleUnit()
        default:
            break
        }
    }

    func previousUnitPart() async {
        if toType == .unit {
            let n = selectedUnitFrom
            if n > 1 {
                await withTaskGroup(of: Void.self) {
                    $0.addTask { [unowned self] in await doUpdateUnitFrom(v: n - 1) }
                    $0.addTask { [unowned self] in await doUpdateUnitTo(v: n - 1) }
                }
            }
        } else if selectedPartFrom > 1 {
            await withTaskGroup(of: Void.self) {
                $0.addTask { [unowned self] in await doUpdatePartFrom(v: selectedPartFrom - 1) }
                $0.addTask { [unowned self] in await doUpdateUnitPartTo() }
            }
        } else if selectedUnitFrom > 1 {
            await withTaskGroup(of: Void.self) {
                $0.addTask { [unowned self] in await doUpdateUnitFrom(v: selectedUnitFrom - 1) }
                $0.addTask { [unowned self] in await doUpdatePartFrom(v: partCount) }
                $0.addTask { [unowned self] in await doUpdateUnitPartTo() }
            }
        }
    }

    func nextUnitPart() async {
        if toType == .unit {
            let n = selectedUnitFrom
            if n < unitCount {
                await withTaskGroup(of: Void.self) {
                    $0.addTask { [unowned self] in await doUpdateUnitFrom(v: n + 1) }
                    $0.addTask { [unowned self] in await doUpdateUnitTo(v: n + 1) }
                }
            }
        } else if selectedPartFrom < partCount {
            await withTaskGroup(of: Void.self) {
                $0.addTask { [unowned self] in await doUpdatePartFrom(v: selectedPartFrom + 1) }
                $0.addTask { [unowned self] in await doUpdateUnitPartTo() }
            }
        } else if selectedUnitFrom < unitCount {
            await withTaskGroup(of: Void.self) {
                $0.addTask { [unowned self] in await doUpdateUnitFrom(v: selectedUnitFrom + 1) }
                $0.addTask { [unowned self] in await doUpdatePartFrom(v: 1) }
                $0.addTask { [unowned self] in await doUpdateUnitPartTo() }
            }
        }
    }

    private func doUpdateUnitPartFrom() async {
        await withTaskGroup(of: Void.self) {
            $0.addTask { [unowned self] in await doUpdateUnitFrom(v: usunitto) }
            $0.addTask { [unowned self] in await doUpdatePartFrom(v: uspartto) }
        }
    }

    private func doUpdateUnitPartTo() async {
        await withTaskGroup(of: Void.self) {
            $0.addTask { [unowned self] in await doUpdateUnitTo(v: usunitfrom) }
            $0.addTask { [unowned self] in await doUpdatePartTo(v: uspartfrom) }
        }
    }

    private func doUpdateSingleUnit() async {
        await withTaskGroup(of: Void.self) {
            $0.addTask { [unowned self] in await doUpdateUnitTo(v: usunitfrom) }
            $0.addTask { [unowned self] in await doUpdatePartFrom(v: 1) }
            $0.addTask { [unowned self] in await doUpdatePartTo(v: partCount) }
        }
    }

    private func doUpdateUnitFrom(v: Int) async {
        guard usunitfrom != v else {return}
        usunitfrom = v
        selectedUnitFromIndex = arrUnits.firstIndex { $0.value == v } ?? 0
        await MUserSetting.update(info: info_usunitfrom, intValue: usunitfrom)
    }

    private func doUpdatePartFrom(v: Int) async {
        guard uspartfrom != v else {return}
        uspartfrom = v
        selectedPartFromIndex = arrParts.firstIndex { $0.value == v } ?? 0
        await MUserSetting.update(info: info_uspartfrom, intValue: uspartfrom)
    }

    private func doUpdateUnitTo(v: Int) async {
        guard usunitto != v else {return}
        usunitto = v
        selectedUnitToIndex = arrUnits.firstIndex { $0.value == v } ?? 0
        await MUserSetting.update(info: info_usunitto, intValue: usunitto)
    }

    private func doUpdatePartTo(v: Int) async {
        guard uspartto != v else {return}
        uspartto = v
        selectedPartToIndex = arrParts.firstIndex { $0.value == v } ?? 0
        await MUserSetting.update(info: info_uspartto, intValue: uspartto)
    }

    static let zeroNote = "O"
    func getNote(word: String) async -> String {
        guard hasDictNote else { return "" }
        let url = selectedDictNote.urlString(word: word, arrAutoCorrect: arrAutoCorrect)
        let html = await RestApi.getHtml(url: url)
        print(html)
        return CommonApi.extractText(from: html, transform: selectedDictNote.transform, template: "") { text,_ in text }
    }

    func getNotes(wordCount: Int, isNoteEmpty: @escaping (Int) -> Bool, getOne: @escaping (Int) async -> Void, allComplete: @escaping () -> Void) async {
        guard hasDictNote else {return}
        var i = 0
        while true {
            while i < wordCount && !isNoteEmpty(i) {
                i += 1
            }
            if i > wordCount {
                allComplete()
                break
            } else {
                if i < wordCount {
                    await getOne(i)
                }
                // wait for the last one to finish
                i += 1
            }
            try! await Task.sleep(nanoseconds: UInt64(selectedDictNote.wait * 1_000_000))
        }
    }

    func clearNotes(wordCount: Int, isNoteEmpty: @escaping (Int) -> Bool, getOne: @MainActor @escaping (Int) async -> Void) async {
        await withTaskGroup(of: Void.self) {
            var i = 0
            while i < wordCount {
                while i < wordCount && !isNoteEmpty(i) {
                    i += 1
                }
                if i < wordCount {
                    let j = i
                    $0.addTask { await getOne(j) }
                }
                i += 1
            }
        }
    }

    func getBlogContent(unit: Int) async -> String {
        (await MUnitBlogPost.getDataByTextbook(selectedTextbook.id, unit: unit))?.content ?? ""
    }
    func getBlogContent() async -> String {
        await getBlogContent(unit: selectedUnitTo)
    }
    func saveBlogContent(content: String) async {
        await MUnitBlogPost.update(selectedTextbook.id, unit: selectedUnitTo, content: content)
    }
}
