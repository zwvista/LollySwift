//
//  WordsUnitDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/18.
//

import SwiftUI

struct WordsUnitDetailView: View {
    @StateObject var vmEdit: WordsUnitDetailViewModel
    // https://stackoverflow.com/questions/56517400/swiftui-dismiss-modal
    @Binding var showDetail: Bool
    var body: some View {
        // https://stackoverflow.com/questions/59702997/can-a-modal-sheet-have-a-navigation-bar-in-swiftui
        NavigationStack {
            Form {
                HStack {
                    Text("id:")
                    Spacer()
                    Text(vmEdit.itemEdit.id)
                }
                HStack {
                    Text("unit:")
                    Spacer()
                    Picker("", selection: $vmEdit.itemEdit.indexUNIT) {
                        ForEach(vmSettings.arrUnits.indices, id: \.self) {
                            Text(vmSettings.arrUnits[$0].label)
                        }
                    }
                }
                HStack {
                    Text("part:")
                    Spacer()
                    Picker("", selection: $vmEdit.itemEdit.indexPART) {
                        ForEach(vmSettings.arrParts.indices, id: \.self) {
                            Text(vmSettings.arrParts[$0].label)
                        }
                    }
                }
                HStack {
                    Text("seqnum:")
                    Spacer()
                    TextField("seqnum", text: $vmEdit.itemEdit.seqnum)
                }
                HStack{
                    Text("wordid:")
                    Spacer()
                    Text(vmEdit.itemEdit.wordid)
                }
                HStack {
                    Text("word:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.word)
                }
                HStack {
                    Text("note:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.note)
                }
                HStack{
                    Text("famiid:")
                    Spacer()
                    Text(vmEdit.itemEdit.famiid)
                }
                HStack{
                    Text("accuracy:")
                    Spacer()
                    Text(vmEdit.itemEdit.accuracy)
                }
            }
            .navigationTitle("Words in Unit (Edit)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            }, trailing: Button("Done") {
                Task {
                    await vmEdit.onOK()
                    showDetail.toggle()
                }
            }.disabled(!vmEdit.isOKEnabled))
        }
    }
}
