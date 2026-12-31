//
//  PhrasesTextbookDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/30.
//

import SwiftUI

struct PhrasesTextbookDetailView: View {
    @StateObject var vmEdit: PhrasesUnitDetailViewModel
    @Binding var showDetail: Bool
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text("id:")
                    Spacer()
                    Text(vmEdit.itemEdit.id)
                }
                HStack {
                    Text("textbook:")
                    Spacer()
                    Text(vmEdit.itemEdit.textbookname)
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
                    Text("phraseid:")
                    Spacer()
                    Text(vmEdit.itemEdit.phraseid)
                }
                HStack {
                    Text("phrase:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.phrase)
                }
                HStack {
                    Text("translation:")
                    Spacer()
                    TextField("", text: $vmEdit.itemEdit.translation)
                }
            }
            .navigationTitle("Phrases in Textbook (Edit)")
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
