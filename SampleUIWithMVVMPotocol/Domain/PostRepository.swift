//
//  PostRepository.swift
//  SampleUIWithMVVMPotocol
//
//  Created by Ajumal Ebrahim on 25/04/2026.
//

protocol PostRepository {
    func fetchPosts() async throws -> [Post]
}
