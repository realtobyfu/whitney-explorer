import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ArtworksTab()
                .tabItem {
                    Image(systemName: "photo.artframe")
                    Text("Artworks")
                }

            ArtistsTab()
                .tabItem {
                    Image(systemName: "person.2")
                    Text("Artists")
                }

            ExhibitionsTab()
                .tabItem {
                    Image(systemName: "building.columns")
                    Text("Exhibitions")
                }
        }
        .tint(.black)
    }
}
