//
//  LangBlogPostsDetailView.swift
//  LollySwiftUI
//
//  Created by 趙偉 on 2022/12/24.
//

import SwiftUI

struct LangBlogPostsDetailView: View {
    @State var item: MLangBlogPost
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
                    Text("title:")
                    Spacer()
                    TextField("title", text: $item.title)
                }
            }
            .navigationTitle("Language Blog Groups(Detail)")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel", role: .cancel) {
                showDetail.toggle()
            })
        }
    }
}
