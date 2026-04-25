//
//  PostLis.swift
//  SampleUIWithMVVMPotocol
//
//  Created by Ajumal Ebrahim on 25/04/2026.
//


import Foundation
import SwiftUI

enum ViewState {
    case loading
    case loaded
    case error(string: String)
}

struct Post: Identifiable, Codable {
    let id: Int
    let title: String
    let body: String
}

@Observable
final class PostCellViewModel {
    let post: Post

    init(post: Post) {
        self.post = post
    }

    var title: String { post.title }
    var body: String { post.body }
}

// MARK: - PostListViewModel
@Observable
final class PostListViewModel {

    var contents: [Post] = []
    var viewState: ViewState = .loading
    var searchText: String = "" {
        didSet {
            filterContentForSearchText(searchText)
        }
    }

    private var allPosts: [Post] = []
    private let repository: PostRepository

    init(repository: PostRepository = PostRepositoryImpl()) {
        self.repository = repository
    }

    // MARK: - Search Logic
    private func filterContentForSearchText(_ searchText: String) {
        guard !searchText.isEmpty else {
            resetToAllPosts()
            return
        }

        let filteredPosts = allPosts.filter { post in
            post.title.lowercased().contains(searchText.lowercased())
        }

        contents = filteredPosts
    }

    private func resetToAllPosts() {
        contents = allPosts
    }

    // MARK: - Fetch Data
    func update() async {
        viewState = .loading

        do {
            let fetchedPosts = try await repository.fetchPosts()

            self.allPosts = fetchedPosts
            self.contents = fetchedPosts

            viewState = fetchedPosts.isEmpty ? .loading : .loaded
        } catch {
            viewState = .error(string: error.localizedDescription)
        }
    }

    // Helper method for creating cell view model (used in View)
    func cellViewModel(for post: Post) -> PostCellViewModel {
        PostCellViewModel(post: post)
    }
}
