import SwiftUI
import HumUpThereCore

/// Поле поиска города через Open-Meteo Geocoding: строка ввода, кнопка «Найти» и
/// список совпадений. Выбранный город отдаётся наружу через `onSelect`.
struct CitySearchField: View {
    @EnvironmentObject private var config: AppConfig
    let onSelect: (CitySearchResult) -> Void
    var showsHint = true

    @State private var query = ""
    @State private var results: [CitySearchResult] = []
    @State private var status: String?
    @State private var statusIsError = false
    @State private var isSearching = false

    private let geocoding = GeocodingClient()

    private var text: T { config.text }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                TextField(text: $query, prompt: Text(text(.citySearchPrompt))) {
                    Text(text(.citySearchLabel))
                }
                .onSubmit { Task { await search() } }

                Button {
                    Task { await search() }
                } label: {
                    Text(isSearching ? text(.citySearching) : text(.citySearchButton))
                }
                .disabled(isSearching || query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if showsHint {
                Text(text(.citySearchHint))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !results.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(results) { result in
                        Button {
                            let picked = result
                            results = []
                            query = ""
                            status = nil
                            statusIsError = false
                            onSelect(picked)
                        } label: {
                            HStack(spacing: 6) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(result.name)
                                    if !result.subtitle.isEmpty {
                                        Text(result.subtitle)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "arrow.right.circle")
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(6)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.secondary.opacity(0.08)))
            }

            if let status {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(statusIsError ? Color.red : Color.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func search() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        isSearching = true
        status = nil
        statusIsError = false
        defer { isSearching = false }

        do {
            let found = try await geocoding.search(
                name: trimmed,
                language: config.resolvedLang.rawValue,
                limit: 5
            )
            results = found
            if found.isEmpty {
                status = text(.citySearchNoResults)
                statusIsError = true
            }
        } catch {
            results = []
            status = text(.citySearchError, error.localizedDescription)
            statusIsError = true
        }
    }
}
