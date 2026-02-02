import SwiftUI

struct ExhibitionsTab: View {
    @State private var viewModel = ExhibitionsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.items.isEmpty {
                    LoadingView()
                } else if let error = viewModel.error, viewModel.items.isEmpty {
                    ErrorView(message: error.localizedDescription) {
                        Task { await viewModel.load() }
                    }
                } else if viewModel.items.isEmpty {
                    EmptyStateView(message: "No exhibitions found")
                } else {
                    scrollContent
                }
            }
            .navigationTitle("Exhibitions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    sortMenu
                }
            }
            .navigationDestination(for: Exhibition.self) { exhibition in
                ExhibitionDetailView(exhibition: exhibition)
            }
            .task {
                if viewModel.items.isEmpty {
                    await viewModel.load()
                }
            }
        }
    }

    private var scrollContent: some View {
        ScrollView {
            ExhibitionListView(
                exhibitions: viewModel.sortedItems,
                hasMore: viewModel.hasMorePages,
                onLoadMore: { await viewModel.loadMore() }
            )
            .padding(.top, 8)
        }
        .refreshable {
            await viewModel.load()
        }
    }

    private var sortMenu: some View {
        Menu {
            ForEach(ExhibitionSort.allCases, id: \.self) { sort in
                Button {
                    viewModel.sortOrder = sort
                } label: {
                    HStack {
                        Text(sort.rawValue)
                        if viewModel.sortOrder == sort {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.primary)
        }
    }
}
