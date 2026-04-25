    //
//  ContentView.swift
//  SampleUIWithMVVMPotocol
//
//  Created by Ajumal Ebrahim on 25/04/2026.
//

import SwiftUI

struct PostListView: View {

    @State private var viewModel = PostListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.viewState {
                case .loading:
                    ProgressView("Loading posts...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .loaded:
                    List(viewModel.contents) { post in
                        let cellVM = viewModel.cellViewModel(for: post)
                        PostCell(viewModel: cellVM)
                    }

                case .error(let message):
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundStyle(.red)

                        Text("Failed to load posts")
                            .font(.headline)

                        Text(message)
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)

                        Button("Retry") {
                            Task {
                                await viewModel.update()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Posts")
            .searchable(text: $viewModel.searchText, prompt: "Search by title...")
            .refreshable {
                await viewModel.update()
            }
            .task {
                await viewModel.update()
            }
        }
    }
}

// MARK: - Cell View
struct PostCell: View {
    let viewModel: PostCellViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(viewModel.title)
                .font(.headline)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    PostListView()
}
