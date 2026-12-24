import SwiftUI
import AppKit
import HumUpThereCore

/// Приветственное окно первого запуска: выбрать город и радиус, не заходя в настройки.
///
/// Показывается только новым пользователям, у которых ещё нет настроенной точки.
/// У тех, кто уже пользовался приложением, флаг `welcomeSeen` подставляется из
/// `locationConfigured`, поэтому обновление ничего им не открывает.
struct WelcomeView: View {
    @EnvironmentObject private var config: AppConfig
    @ObservedObject var viewModel: RadarViewModel
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openWindow) private var openWindow

    @State private var selected: CitySearchResult?

    private var text: T { config.text }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            Divider()
            if let selected {
                selectedStep(selected)
            } else {
                searchStep
            }
        }
        .padding(22)
        .frame(width: 460)
        .onAppear {
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "airplane.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(Color.accentColor)
            VStack(alignment: .leading, spacing: 4) {
                Text(text(.welcomeTitle))
                    .font(.title2)
                    .bold()
                Text(text(.welcomeSubtitle))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var searchStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            CitySearchField { city in
                config.saveCoordinates(
                    latitude: city.latitude,
                    longitude: city.longitude,
                    placeName: city.displayName
                )
                selected = city
            }

            HStack {
                Button {
                    config.completeWelcome()
                    openWindow(id: AppWindow.settings)
                    dismissWindow(id: AppWindow.welcome)
                } label: {
                    Text(text(.welcomeManual))
                }

                Spacer()

                Button {
                    config.completeWelcome()
                    dismissWindow(id: AppWindow.welcome)
                } label: {
                    Text(text(.welcomeSkip))
                }
            }
        }
    }

    private func selectedStep(_ city: CitySearchResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(city.displayName)
                        .font(.headline)
                    Text(String(format: "%.4f, %.4f", city.latitude, city.longitude))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(text(.welcomeRadiusLabel))
                .font(.subheadline)
            Picker("", selection: $config.radiusKm) {
                ForEach(RadiusOption.allCases) { option in
                    Text(option.label).tag(option.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            Text(text(.welcomeDoneHint))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Button {
                    selected = nil
                } label: {
                    Text(text(.welcomeChangeCity))
                }
                Spacer()
                Button {
                    finish()
                } label: {
                    Text(text(.welcomeDone))
                }
                .keyboardShortcut(.defaultAction)
            }
        }
    }

    private func finish() {
        config.completeWelcome()
        Task { await viewModel.refresh() }
        dismissWindow(id: AppWindow.welcome)
    }
}
