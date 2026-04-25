//
//  PostList.swift
//  SampleUIWithMVVMPotocol
//
//  Created by Ajumal Ebrahim on 25/04/2026.
//

final class PostRepositoryImpl: PostRepository {
    func fetchPosts() async throws -> [Post] {
        // Simulate network delay
        try await Task.sleep(for: .seconds(1))

        // Return sample data (replace with real API call)
        return (1...15).map { i in
            Post(
                id: i,
                title: "Post Title \(i)",
                body: "This is the body content for post number \(i). It can be longer in real apps."
            )
        }
    }
}
