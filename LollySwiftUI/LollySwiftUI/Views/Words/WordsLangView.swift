//
//  WordsLangView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/15.
//

import SwiftUI

struct WordsLangView: View {
    @Binding var navPath: NavigationPath
    @StateObject var vm = WordsLangViewModel()
    @State var showDetail = false
    @State var showDetailEdit = false
    @State var showDetailAdd = false
    @State var showItemMore = false
    @State var showDelete = false
    @State var selectedItem = MLangWord()
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                SearchBar(text: $vm.textFilter, placeholder: "Filter") { _ in }
                Picker("", selection: $vm.scopeFilter) {
                    ForEach(SettingsViewModel.arrScopeWordFilters, id: \.self) { s in
                        Text(s)
                    }
                }
                .background(Color.color2)
                .tint(.white)
            }
            List {
                ForEach(vm.arrWords, id: \.id) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.word)
                                .font(.title)
                                .foregroundColor(Color.color2)
                            Text(item.note)
                                .foregroundColor(Color.color3)
                        }
                        Spacer()
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                            .onTapGesture {
                                navPath.append(item)
                            }
                    }
                    .contentShape(Rectangle())
                    .frame(maxWidth: .infinity)
                    .onTapGesture {
                        AppDelegate.speak(string: item.word)
                    }
                    .swipeActions(allowsFullSwipe: false) {
                        Button("More") {
                            selectedItem = item
                            showItemMore.toggle()
                        }
                        Button("Delete", role: .destructive) {
                            selectedItem = item
                            showDelete.toggle()
                        }
                    }
                }
            }
            .task {
                await vm.reload()
            }
           .refreshable {
                await vm.reload()
            }
            .alert(Text("delete"), isPresented: $showDelete, actions: {
                Button("No", role: .cancel) {}
                Button("Yes", role: .destructive) {
                    
                }
            }, message: {
                Text(selectedItem.wordnote)
            })
            .alert(Text("Word"), isPresented: $showItemMore, actions: {
                Button("Delete", role: .destructive) {
                    showDelete.toggle()
                }
                Button("Edit") {
                    showDetailEdit.toggle()
                }
                Button("Copy Word") {
                    iOSApi.copyText(selectedItem.word)
                }
                Button("Google Word") {
                    iOSApi.googleString(selectedItem.word)
                }
                Button("Online Dictionary") {
                    let itemDict = vmSettings.arrDictsReference.first { $0.dictname == vmSettings.selectedDictReference.dictname }!
                    let url = itemDict.urlString(word: selectedItem.word, arrAutoCorrect: vmSettings.arrAutoCorrect)
                    UIApplication.shared.open(url(string: url)!)
                }
            }, message: {
                Text(selectedItem.wordnote)
            })
            .toolbar {
                ToolbarItemGroup {
                    Button("Add") {
                        showDetailAdd.toggle()
                    }
                }
            }
            .navigationDestination(for: MLangWord.self) { item in
                let index = vm.arrWords.firstIndex(of: item)!
                let (start, end) = getPreferredRangeFromArray(index: index, length: vm.arrWords.count, preferredLength: 50)
                WordsDictView(vm: WordsDictViewModel(arrWords: vm.arrWords[start ..< end].map(\.word), selectedWordIndex: index))
            }
            .sheet(isPresented: $showDetailEdit) {
                WordsLangDetailView(vmEdit: WordsLangDetailViewModel(vm: vm, item: selectedItem), showDetail: $showDetailEdit)
            }
            .sheet(isPresented: $showDetailAdd) {
                WordsLangDetailView(vmEdit: WordsLangDetailViewModel(vm: vm, item: vm.newLangWord()), showDetail: $showDetailAdd)
            }
        }
    }
}
