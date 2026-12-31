//
//  WordsLangDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct WordsLangDetailView: View {
    @StateObject var vmEdit: WordsLangDetailViewModel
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
            .navigationTitle("Words in Language (Edit)")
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
