import SwiftUI

@main
struct REZKATVApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct Movie: Identifiable, Hashable {
    let id: String
    let title: String
    let year: Int
    let genre: String
    let description: String
    let symbol: String
    let colors: [Color]

    static let samples: [Movie] = [
        .init(id: "m1", title: "Тихая гавань", year: 2021, genre: "Триллер", description: "В небольшом приморском городе исчезновение человека раскрывает тайну, которую местные жители хранили годами.", symbol: "water.waves", colors: [.indigo, .black]),
        .init(id: "m2", title: "Последний сигнал", year: 2021, genre: "Фантастика", description: "Неожиданный сигнал из космоса меняет привычный ход жизни исследовательской станции.", symbol: "antenna.radiowaves.left.and.right", colors: [.blue, .purple]),
        .init(id: "m3", title: "Чёрный лёд", year: 2021, genre: "Триллер", description: "Следователь приезжает на север, чтобы расследовать дело, в котором никто не хочет говорить правду.", symbol: "snowflake", colors: [.cyan, .blue]),
        .init(id: "m4", title: "Город без сна", year: 2022, genre: "Драма", description: "Несколько историй незнакомцев пересекаются в одном большом городе за одну ночь.", symbol: "building.2", colors: [.purple, .pink]),
        .init(id: "m5", title: "Глубина", year: 2023, genre: "Приключения", description: "Команда исследователей отправляется туда, где ещё не ступала нога человека.", symbol: "water", colors: [.teal, .blue]),
        .init(id: "m6", title: "Предел риска", year: 2021, genre: "Боевик", description: "Одна ошибка запускает цепочку событий, остановить которую становится всё сложнее.", symbol: "flame", colors: [.orange, .red]),
        .init(id: "m7", title: "Тонкая грань", year: 2024, genre: "Детектив", description: "Улики указывают на невозможное, а единственный свидетель не помнит собственного имени.", symbol: "eye", colors: [.gray, .indigo]),
        .init(id: "m8", title: "Второй шанс", year: 2020, genre: "Комедия", description: "Случайная встреча превращает обычную неделю в череду невероятных совпадений.", symbol: "sparkles", colors: [.yellow, .orange])
    ]
}

struct ContentView: View {
    @State private var selectedGenre = "Все жанры"
    @State private var selectedYear = "Все годы"
    @State private var searchText = ""
    @State private var favorites = Set(UserDefaults.standard.stringArray(forKey: "favoriteMovieIDs") ?? [])
    @State private var showFavorites = false
    @State private var selectedMovie: Movie?

    private let genres = ["Все жанры", "Боевик", "Детектив", "Драма", "Комедия", "Приключения", "Триллер", "Фантастика"]
    private let years = ["Все годы"] + (2000...2026).reversed().map(String.init)

    private var filteredMovies: [Movie] {
        Movie.samples.filter { movie in
            (selectedGenre == "Все жанры" || movie.genre == selectedGenre) &&
            (selectedYear == "Все годы" || String(movie.year) == selectedYear) &&
            (!showFavorites || favorites.contains(movie.id)) &&
            (searchText.isEmpty || movie.title.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 26) {
                header
                filters
                if filteredMovies.isEmpty {
                    ContentUnavailableView("Ничего не найдено", systemImage: "film", description: Text("Измени жанр, год или поисковый запрос."))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.horizontal) {
                        LazyHStack(alignment: .top, spacing: 28) {
                            ForEach(filteredMovies) { movie in
                                MoviePoster(movie: movie, isFavorite: favorites.contains(movie.id)) {
                                    selectedMovie = movie
                                }
                            }
                        }
                        .padding(.vertical, 18)
                        .padding(.horizontal, 8)
                    }
                }
                Spacer(minLength: 0)
                footer
            }
            .padding(.horizontal, 68)
            .padding(.top, 42)
            .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
            .navigationDestination(item: $selectedMovie) { movie in
                MovieDetailView(movie: movie, isFavorite: favorites.contains(movie.id)) {
                    toggleFavorite(movie)
                }
            }
        }
        .onChange(of: favorites) { _, value in
            UserDefaults.standard.set(Array(value), forKey: "favoriteMovieIDs")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text("REZKA")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .tracking(2)
                Text("ТВОЙ КИНОТЕАТР")
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(4)
                    .foregroundStyle(.white.opacity(0.48))
            }
            Spacer()
            Button {
                showFavorites.toggle()
            } label: {
                Label(showFavorites ? "Весь каталог" : "Избранное", systemImage: showFavorites ? "square.grid.2x2" : "heart.fill")
            }
            .buttonStyle(.bordered)
            .tint(showFavorites ? .white : .red)
        }
    }

    private var filters: some View {
        HStack(spacing: 18) {
            TextField("Поиск фильмов", text: $searchText)
                .frame(maxWidth: 360)
            Picker("Жанр", selection: $selectedGenre) {
                ForEach(genres, id: \.self) { Text($0).tag($0) }
            }
            .frame(maxWidth: 240)
            Picker("Год", selection: $selectedYear) {
                ForEach(years, id: \.self) { Text($0).tag($0) }
            }
            .frame(maxWidth: 190)
            Spacer()
            Text("\(filteredMovies.count) фильмов")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var footer: some View {
        HStack {
            Text("ЛИЧНЫЙ КЛИЕНТ ДЛЯ APPLE TV")
            Spacer()
            Text("ПРОТОТИП ИНТЕРФЕЙСА")
        }
        .font(.system(size: 11, weight: .medium))
        .tracking(1.5)
        .foregroundStyle(.white.opacity(0.32))
    }

    private func toggleFavorite(_ movie: Movie) {
        if favorites.contains(movie.id) { favorites.remove(movie.id) }
        else { favorites.insert(movie.id) }
    }
}

struct MoviePoster: View {
    let movie: Movie
    let isFavorite: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay {
                            Image(systemName: movie.symbol)
                                .font(.system(size: 62, weight: .light))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        .frame(width: 210, height: 300)
                    if isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.title3)
                            .foregroundStyle(.red)
                            .padding(14)
                    }
                }
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(1)
                    .frame(width: 210, alignment: .leading)
                Text("\(movie.year)  ·  \(movie.genre)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 210, alignment: .leading)
            }
        }
        .buttonStyle(.card)
    }
}

struct MovieDetailView: View {
    let movie: Movie
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: 54) {
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay { Image(systemName: movie.symbol).font(.system(size: 100, weight: .light)) }
                .frame(width: 300, height: 430)
            VStack(alignment: .leading, spacing: 22) {
                Text(movie.title).font(.system(size: 42, weight: .bold))
                Text("\(movie.year)  ·  \(movie.genre)").font(.title3).foregroundStyle(.secondary)
                Text(movie.description).font(.title3).lineSpacing(6).frame(maxWidth: 620, alignment: .leading)
                Button(action: onToggleFavorite) {
                    Label(isFavorite ? "Убрать из избранного" : "В избранное", systemImage: isFavorite ? "heart.slash" : "heart")
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                Text("Подключение каталога и воспроизведения HDRezka будет добавлено после проверки разрешённого способа интеграции.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: 620, alignment: .leading)
            }
        }
        .padding(60)
        .background(Color(red: 0.035, green: 0.04, blue: 0.055).ignoresSafeArea())
    }
}
