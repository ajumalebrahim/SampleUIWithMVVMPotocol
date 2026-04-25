//
//  PostLis.swift
//  SampleUIWithMVVMPotocol
//
//  Created by Ajumal Ebrahim on 25/04/2026.
//


import Foundation
import SwiftUI  // for @Observable, etc.

enum ViewState {
    case loading
    case loaded
    case error(string: String)
}

// MARK: - Models (example)
struct Post: Identifiable, Codable {
    let id: Int
    let title: String
    // add other properties as needed
}

// MARK: - Repository Protocol (for testability)
protocol PostRepository {
    func fetchPosts() async throws -> [Post]
}

final class ApiRepository: PostRepository {
    func fetchPosts() async throws -> [Post] {
        // Your real networking here (URLSession, etc.)
        // For demo:
        try await Task.sleep(for: .seconds(1))
        return (1...10).map { Post(id: $0, title: "Post \($0)") }
    }
}

// MARK: - Cell ViewModel Protocol (simple)
protocol ContentCellViewModelProtocol {
    associatedtype Content
    init(content: Content)
    // Add any computed properties for the cell (title, image, etc.)
}

// Concrete cell VM
@Observable
final class PostCellViewModel: ContentCellViewModelProtocol {
    let content: Post

    init(content: Post) {
        self.content = content
    }

    var title: String { content.title }
    // Add more as needed
}

// MARK: - Generic ContentListViewModel
@Observable
final class ContentListViewModel<Content, CellVM: ContentCellViewModelProtocol>
where CellVM.Content == Content {

    var contents: [Content] = []
    var allContents: [Content] = []  // for search reset
    var viewState: ViewState = .loading
    var searchText: String = "" {
        didSet {
            filterContentForSearchText(searchText)
        }
    }

    private let repository: any PostRepository  // existential for flexibility
    private let makeCellViewModel: (Content) -> CellVM

    init(repository: any PostRepository = ApiRepository(),
         makeCellViewModel: @escaping (Content) -> CellVM) {
        self.repository = repository
        self.makeCellViewModel = makeCellViewModel
    }

    private func filterContentForSearchText(_ text: String) {
        guard !text.isEmpty else {
            contents = allContents
            return
        }

        // This assumes Content is Post; generalize if needed with a protocol
        if let posts = contents as? [Post], let allPosts = allContents as? [Post] {
            let filtered = allPosts.filter {
                $0.title.lowercased().contains(text.lowercased())
            }
            contents = filtered as? [Content] ?? []
        }
    }

    func update() async {
        viewState = .loading
        do {
            let fetched = try await repository.fetchPosts()
            allContents = fetched as? [Content] ?? []
            contents = allContents
            viewState = fetched.isEmpty ? .loading : .loaded  // or add .empty state if desired
        } catch {
            viewState = .error(string: error.localizedDescription)
        }
    }

    // Helper to create cell VM (used in View)
    func cellViewModel(for content: Content) -> CellVM {
        makeCellViewModel(content)
    }
}

// For your concrete PostList
typealias PostListViewModel = ContentListViewModel<Post, PostCellViewModel>

extension ContentListViewModel where Content == Post, CellVM == PostCellViewModel {
    convenience init(repository: any PostRepository = ApiRepository()) {
        self.init(repository: repository) { PostCellViewModel(content: $0) }
    }
}
