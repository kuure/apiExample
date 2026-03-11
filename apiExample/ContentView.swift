//
//  ContentView.swift
//  apiExample
//
//  Created by jlk on 3/9/26.
//


import SwiftUI
// gives errors without this, but is suppposed to be part of SwiftUI...?
import Combine


// MARK: - Model
// this defines the data you will be encountering and using
// from the results; you don't have to use all the data,
// but you must specify all the items you will use
struct User: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
}



// MARK: - API Service
// this abstracts / encapsulates the data retrival process
final class APIService {
    
    // this is a very commonly used testing endpoint
    private let usersURL = URL(string: "https://jsonplaceholder.typicode.com/users")

    // go get the data, using 'async' so it runs behind the scenes
    // it references the 'User' model from above...
    func fetchUsers() async -> [User] {
        guard let url = usersURL,
              // try and fetch the data from the URL, if not return an empty array
              let (data, _) = try? await URLSession.shared.data(from: url)
        else { return [] }

        // take the JSON data and turn it into something SwiftUI can use, OR return an empty array
        return (try? JSONDecoder().decode([User].self, from: data)) ?? []
    }
}



// MARK: - ViewModel
// this sort of wrangles it all together
@MainActor
final class UserViewModel: ObservableObject {
    // sets up an empty array named 'users'
    @Published private(set) var users: [User] = []
    // sets up the APIService() tool above...
    private let service = APIService()
    // asychronously gets the user data
    func getUsers() async {
        users = await service.fetchUsers()
    }
}



// MARK: - View
// this is the part you actually see...
struct ContentView: View {
    
    // this calls the UserViewModel() above, which gets the data
    @StateObject private var viewModel = UserViewModel()

    // the usual SwiftUI layout stuff../
    var body: some View {
        NavigationStack {
            // make List of all of the returned users...
            List(viewModel.users) { user in
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.name)
                        .font(.headline)
                    Text(user.email)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Users")
        }
        // this says "wait until all the getUsers() stuff is done before showing this...
        .task { await viewModel.getUsers() }
    }
}



#Preview {
    ContentView()
}









/*

import SwiftUI
import Combine


// MARK: - Endpoint
protocol Endpoint {
    associatedtype Response: Decodable
    var url: URL { get }
}


// MARK: - Network Client
protocol NetworkClientProtocol {
    func request<E: Endpoint>(_ endpoint: E) async throws -> E.Response
}

final class NetworkClient: NetworkClientProtocol {

    private let decoder = JSONDecoder()

    func request<E: Endpoint>(_ endpoint: E) async throws -> E.Response {

        let (data, response) = try await URLSession.shared.data(from: endpoint.url)

        guard let http = response as? HTTPURLResponse,
              200..<300 ~= http.statusCode else {
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(E.Response.self, from: data)
    }
}


// MARK: - Repository
final class Repository {

    private let client: NetworkClientProtocol

    init(client: NetworkClientProtocol = NetworkClient()) {
        self.client = client
    }

    func fetch<E: Endpoint>(_ endpoint: E) async throws -> E.Response {
        try await client.request(endpoint)
    }
}


// MARK: - Generic Remote ViewModel
@MainActor
final class RemoteDataViewModel<E: Endpoint>: ObservableObject {

    @Published private(set) var data: E.Response?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository: Repository
    private let endpoint: E

    init(endpoint: E, repository: Repository = Repository()) {
        self.endpoint = endpoint
        self.repository = repository
    }

    func load() async {

        isLoading = true
        errorMessage = nil

        do {
            data = try await repository.fetch(endpoint)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}


// MARK: - Example Models
struct User: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
}

struct Post: Codable, Identifiable {
    let id: Int
    let title: String
}


// MARK: - Example Endpoints
enum API {

    struct Users: Endpoint {

        var url: URL {
            URL(string: "https://jsonplaceholder.typicode.com/users")!
        }

        typealias Response = [User]
    }

    struct Posts: Endpoint {

        var url: URL {
            URL(string: "https://jsonplaceholder.typicode.com/posts")!
        }

        typealias Response = [Post]
    }
}


// MARK: - Example View
struct ContentView: View {

    @StateObject
    private var viewModel = RemoteDataViewModel(endpoint: API.Users())

    var body: some View {

        NavigationStack {

            Group {

                if viewModel.isLoading {

                    ProgressView()

                } else if let error = viewModel.errorMessage {

                    Text(error)

                } else if let users = viewModel.data {

                    List(users) { user in
                        VStack(alignment: .leading) {
                            Text(user.name)
                            Text(user.email)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Remote Data")
        }
        .task {
            await viewModel.load()
        }
    }
}

#Preview {
    ContentView()
}



*/


