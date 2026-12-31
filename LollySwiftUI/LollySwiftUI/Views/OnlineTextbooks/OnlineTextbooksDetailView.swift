//
//  OnlineTextbooksDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct OnlineTextbooksDetailView: View {
    @State var item: MOnlineTextbook
    @Binding var showDetail: Bool
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text("id:")
                    Spacer()
                    Text("\(item.id)")
                }
                HStack {
                    Text("textbook:")
                    Spacer()
                    Text(item.textbookname)
                }
                HStack {
                    Text("unit:")
                    Spacer()
//                    TextField("unit", text: $item.unit, formatter: NumberFormatter())
                }
                HStack {
                    Text("title:")
                    Spacer()
                    TextField("note", text: $item.title)
                }
                HStack {
                    Text("url:")
                    Spacer()
                    TextField("note", text: $item.url)
                }
            }
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            })
        }
    }
}
