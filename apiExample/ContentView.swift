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
