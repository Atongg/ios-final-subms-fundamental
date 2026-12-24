# katalog-v2

Aplikasi iOS katalog video game berbasis **UIKit (100% programmatic UI)** yang terintegrasi dengan **RAWG Video Games Database API** serta menggunakan **Core Data** untuk penyimpanan daftar game favorit secara lokal. Proyek ini dibuat sebagai submission kelas *Belajar Fundamental Aplikasi iOS* (Dicoding).

---

## Fitur Utama

1. **Beranda (Daftar & Pencarian Game)**
   - Mengambil daftar game dari endpoint `/games` RAWG API (`defaultPageSize = 20`).
   - **Live Search** menggunakan `UISearchController` dengan *debounce* `0.45` detik untuk mengurangi request berlebih saat mengetik.
   - **Pull-to-Refresh** (`UIRefreshControl`) untuk memuat ulang daftar game.
   - Manajemen state UI eksplisit (`ViewState`: `.loading`, `.loaded`, `.empty`, `.error`) dengan 6 baris *skeleton shimmer* (`ShimmerGameCell`), banner loading, tampilan kosong, dan tombol **Coba Lagi** saat gagal memuat.

2. **Detail Game & Toggle Favorit**
   - Menampilkan preview judul dan gambar sampul secara instan sebelum request detail (`/games/{id}`) selesai.
   - Menampilkan rating rata-rata, jumlah ulasan, skor **Metacritic**, informasi terstruktur (`Tanggal Rilis`, `Estimasi Bermain`, `Genre`, `Platform`, `Developer`, `Publisher`, `Website`), dan `Deskripsi`.
   - **Tombol Favorit (`heart` / `heart.fill`)** di pojok kanan navigation bar:
     - Saat halaman detail dibuka, status favorit langsung dicek dari Core Data dan disimpan di state `isFavorite`.
     - Ikon berubah menjadi `heart.fill` berwarna merah (`.systemRed`) jika item sudah tersimpan di favorit, atau `heart` jika belum.
     - Menekan tombol akan menambah atau menghapus game dari Core Data sesuai status `isFavorite`.

3. **Daftar Favorit (Core Data)**
   - Halaman tab **Favorit** terpisah dari halaman utama (**Beranda**).
   - Data game disimpan secara persisten di Core Data (`FavoriteGameEntity`) menggunakan `id` game dari RAWG API sebagai `uniquenessConstraint` (primary key) untuk mencegah duplikasi data.
   - Menampilkan daftar game favorit (gambar, judul, tanggal rilis lokal `id_ID`, rating, dan badge Metacritic) menggunakan `GameTableViewCell`.
   - Mendukung **tap item** untuk membuka halaman detail dan **swipe-to-delete** untuk menghapus game dari daftar favorit.
   - Menampilkan **Empty State** (`heart.slash`, teks *"Belum Ada Game Favorit"*, dan petunjuk penggunaan) saat belum ada data tersimpan.

4. **Halaman About**
   - Menampilkan profil pengembang (`Amran`, badge `iOS Developer`, dan bio) dengan aset foto `myphoto` yang menyesuaikan rasio aspek (rata atas untuk portrait, rata tengah untuk landscape) serta fallback SF Symbol `person.crop.circle.fill`.

5. **UI/UX, Aksesibilitas, & Performa**
   - Mendukung **Dynamic Type** (`UIFont.preferredFont(forTextStyle:)` + `adjustsFontForContentSizeCategory = true`).
   - Mendukung **Light & Dark Mode** dengan warna semantik UIKit dan pembaruan warna gradient pada `ShimmerView`.
   - Caching gambar di memori dengan `NSCache<NSURL, UIImage>` (`countLimit = 150`) serta pembatalan task unduhan saat cell di-reuse.

---

## Mockup Desain

Referensi wireframe antarmuka tersimpan di folder [`mockup/`](mockup):

| Layar | Deskripsi | File |
| --- | --- | --- |
| **Beranda** | Pencarian item, daftar kartu game, dan tab bar 3 tab | [beranda_screen.jpg](mockup/beranda_screen.jpg) |
| **Detail Game** | Gambar sampul, tombol favorit `♥`, info game, dan deskripsi | [detail_screen.jpg](mockup/detail_screen.jpg) |
| **Favorit (Terisi)** | Daftar game favorit dari Core Data dan *swipe-to-delete* | [favorite_screen.jpg](mockup/favorite_screen.jpg) |
| **Favorit (Kosong)** | Placeholder *empty state* saat daftar favorit kosong | [favorite_empty_screen.jpg](mockup/favorite_empty_screen.jpg) |
| **About** | Kartu profil pengembang dengan tab bar 3 tab | [profile_screen.jpg](mockup/profile_screen.jpg) |

---

## Arsitektur & Struktur Proyek

Proyek menerapkan pola **MVC** dengan pemisahan eksplisit antara layer **Persistence (Core Data)**, **Services (Networking & Image Loading)**, **Models**, **Controllers**, dan **Views**:

```text
source/
├── .gitignore
├── .swiftlint.yml
├── README.md
├── katalog-v2.xcodeproj/
│   └── project.xcproj
├── mockup/
│   ├── beranda_screen.jpg
│   ├── detail_screen.jpg
│   ├── favorite_empty_screen.jpg
│   ├── favorite_screen.jpg
│   └── profile_screen.jpg
└── katalog-v2/
    ├── AppDelegate.swift
    ├── SceneDelegate.swift
    ├── Info.plist
    ├── Assets.xcassets/
    ├── Base.lproj/
    │   ├── LaunchScreen.storyboard
    │   └── Main.storyboard
    ├── Config/
    │   └── APIConfig.swift
    ├── Models/
    │   └── GameModels.swift
    ├── Persistence/
    │   ├── CoreDataStack.swift
    │   ├── FavoriteGameEntity.swift
    │   ├── FavoriteStore.swift
    │   └── KatalogModel.xcdatamodeld/
    ├── Services/
    │   ├── ImageLoader.swift
    │   └── RAWGService.swift
    ├── Helpers/
    │   └── DateFormatterHelper.swift
    ├── Controllers/
    │   ├── AboutViewController.swift
    │   ├── FavoritesViewController.swift
    │   ├── GameDetailViewController.swift
    │   └── HomeViewController.swift
    └── Views/
        ├── Cells/
        │   ├── GameTableViewCell.swift
        │   └── ShimmerGameCell.swift
        └── Components/
            ├── RemoteImageView.swift
            └── ShimmerView.swift
```

> **Pemisahan Database & View:** Seluruh kode `CoreData` (`NSPersistentContainer`, `NSManagedObject`, `NSFetchRequest`) terisolasi di dalam `katalog-v2/Persistence/`. View Controller hanya berinteraksi melalui protokol `FavoriteStoring` dengan model domain `Game`.

---

## Daftar Class, Function, & Method Utama

### 1. App & Navigation
- **`AppDelegate`** (`katalog-v2/AppDelegate.swift`)
  - `application(_:didFinishLaunchingWithOptions:)` — Inisialisasi lifecycle aplikasi.
  - `application(_:configurationForConnecting:options:)` — Mengonfigurasi `UISceneConfiguration`.
  - `application(_:didDiscardSceneSessions:)` — Menangani scene session yang dibuang.
- **`SceneDelegate`** (`katalog-v2/SceneDelegate.swift`)
  - `scene(_:willConnectTo:options:)` — Membangun `UITabBarController` secara programatik dengan 3 tab (`Beranda`, `Favorit`, `About`), masing-masing dibungkus `UINavigationController`.

### 2. Config & Models
- **`APIConfig`** (`katalog-v2/Config/APIConfig.swift`)
  - `baseURL`, `defaultPageSize`, `apiKey`, dan properti komputasi `isAPIKeyConfigured` untuk validasi API key RAWG.
- **`GameModels`** (`katalog-v2/Models/GameModels.swift`)
  - `GameListResponse`, `Game`, `GameDetail`, `NamedItem`, `PlatformWrapper` (seluruhnya `Decodable`).
  - `Game.init(detail:)` — Mengonversi `GameDetail` menjadi `Game` agar siap disimpan ke daftar favorit.

### 3. Persistence (Core Data)
- **`CoreDataStack`** (`katalog-v2/Persistence/CoreDataStack.swift`)
  - `init(inMemory:managedObjectModel:)` — Memuat model `KatalogModel.momd` dan persistent store (mendukung SQLite produksi maupun `NSInMemoryStoreType` untuk pengujian) dengan `NSMergeByPropertyObjectTrumpMergePolicy`.
  - `saveContext()` — Menyimpan perubahan pada `viewContext` jika `hasChanges` bernilai `true`, atau `rollback()` saat gagal.
- **`FavoriteGameEntity`** (`katalog-v2/Persistence/FavoriteGameEntity.swift`)
  - `fetchRequest()` — Membuat `NSFetchRequest<FavoriteGameEntity>`.
  - `update(from:createdAt:)` — Memetakan properti dari `Game` ke atribut entitas Core Data.
  - `toGame()` — Mengonversi entitas Core Data kembali ke struct `Game`.
- **`FavoriteStoring` & `FavoriteStore`** (`katalog-v2/Persistence/FavoriteStore.swift`)
  - `isFavorite(gameID:)` — Memastikan apakah game dengan `id` tertentu sudah tersimpan di daftar favorit.
  - `fetchFavorites()` — Mengambil seluruh game favorit dari Core Data, diurutkan dari `createdAt` terbaru.
  - `addFavorite(_:)` — Menyimpan atau memperbarui game menggunakan `id` sebagai kunci unik agar tidak duplikat, lalu mengirim notifikasi `.favoritesDidChange`.
  - `removeFavorite(gameID:)` — Menghapus game berdasarkan `id` dari Core Data, lalu mengirim notifikasi `.favoritesDidChange`.
  - `fetchEntity(by:)` — Helper internal untuk mencari satu entitas berdasarkan `id`.

### 4. Services & Helpers
- **`RAWGService` & `NetworkError`** (`katalog-v2/Services/RAWGService.swift`)
  - `fetchGames(pageSize:searchQuery:completion:)` — Mengambil daftar game (dengan parameter pencarian opsional) dari `/games`.
  - `fetchGameDetail(id:completion:)` — Mengambil detail lengkap game dari `/games/{id}`.
  - `request(path:queryItems:completion:)` — Helper generik `URLSession` dengan validasi API key, status HTTP `200...299`, dan decoding JSON ke tipe `Decodable`.
- **`ImageLoader`** (`katalog-v2/Services/ImageLoader.swift`)
  - `loadImage(from:completion:)` — Mengunduh gambar secara asinkron dengan caching memori (`NSCache`) dan mengembalikan `URLSessionDataTask?` agar dapat dibatalkan.
- **`DateFormatterHelper`** (`katalog-v2/Helpers/DateFormatterHelper.swift`)
  - `formatReleaseDate(_:)` — Memformat string tanggal `"yyyy-MM-dd"` menjadi tanggal medium lokal Indonesia (`id_ID`), dengan fallback `"Belum diketahui"`.

### 5. View Controllers
- **`HomeViewController`** (`katalog-v2/Controllers/HomeViewController.swift`)
  - `setupNavigation()` & `setupUI()` — Menyiapkan judul besar, `UISearchController`, `UITableView`, `UIRefreshControl`, banner loading, dan status view.
  - `loadGames(query:showShimmer:)` — Memanggil `RAWGService.shared.fetchGames` dan mencegah hasil kueri lama menimpa kueri terbaru.
  - `applyState(_:)` — Mengatur tampilan untuk `.loading`, `.loaded`, `.empty`, dan `.error`.
  - `didPullToRefresh()`, `didTapRetry()`, delegate `UITableViewDataSource`/`UITableViewDelegate`, serta `UISearchResultsUpdating`/`UISearchBarDelegate` (debounce `0.45` detik).
- **`GameDetailViewController`** (`katalog-v2/Controllers/GameDetailViewController.swift`)
  - `setupUI()` & `setupLoadingCard()` — Menyusun layout scrollable dan blok shimmer loading.
  - `fetchDetail()` & `setLoading(_:)` — Mengambil detail game dari API dan mengatur state loading/error.
  - `checkFavoriteStatus()` & `updateFavoriteButtonAppearance()` — Mengecek status favorit saat masuk halaman dan memperbarui ikon `heart` / `heart.fill`.
  - `didTapFavorite()` — Menambah atau menghapus favorit di `FavoriteStore` berdasarkan nilai `isFavorite`.
  - `render(detail:)` & `addInfoRow(title:value:)` — Menampilkan seluruh metadata dan deskripsi game.
- **`FavoritesViewController`** (`katalog-v2/Controllers/FavoritesViewController.swift`)
  - `setupNavigation()`, `setupUI()`, & `observeFavoritesChanges()` — Menyiapkan tabel favorit, empty state view, dan observer `.favoritesDidChange`.
  - `loadFavorites()` & `updateViewState()` — Memuat ulang daftar favorit dari `FavoriteStore` dan beralih otomatis antara daftar dan empty state.
  - `tableView(_:didSelectRowAt:)` — Membuka `GameDetailViewController` untuk item yang dipilih.
  - `tableView(_:trailingSwipeActionsConfigurationForRowAt:)` — Menyediakan aksi *swipe-to-delete* (`Hapus`).
- **`AboutViewController`** (`katalog-v2/Controllers/AboutViewController.swift`)
  - `setupUI()` & `configureAvatarImage()` — Menyusun kartu profil dan menyesuaikan layout gambar `myphoto` berdasarkan rasio aspek.

### 6. Custom Views & Cells
- **`GameTableViewCell`** (`katalog-v2/Views/Cells/GameTableViewCell.swift`)
  - `configure(with:)` — Mengisi thumbnail, judul, tanggal rilis, rating, dan warna badge Metacritic (hijau ≥ 75, oranye ≥ 50, merah < 50).
  - `prepareForReuse()` & `updateCardAppearance(isActive:animated:)` — Membatalkan download gambar saat reuse dan memberi animasi sentuh.
- **`ShimmerGameCell`** (`katalog-v2/Views/Cells/ShimmerGameCell.swift`)
  - `startAnimating()` — Menjalankan efek shimmer pada placeholder cell.
- **`RemoteImageView`** (`katalog-v2/Views/Components/RemoteImageView.swift`)
  - `setImage(urlString:loadingText:)` & `cancelLoading()` — Memuat gambar URL dengan status shimmer + indikator loading serta fallback ikon `gamecontroller.fill`.
  - `showLoading(text:)`, `showImage(_:)`, `showPlaceholder()` — Mengatur state internal komponen gambar.
- **`ShimmerView`** (`katalog-v2/Views/Components/ShimmerView.swift`)
  - `startShimmer()`, `stopShimmer()`, & `updateGradientColors()` — Animasi `CAGradientLayer` dan adaptasi warna saat tema berubah.

---

## Cara Menjalankan Proyek & Linting

### Prasyarat
- **Xcode** (proyek dibuat dengan format Xcode 27 / `project.xcproj`).
- **SwiftLint** (opsional untuk pengecekan *code convention*, terpasang via `brew install swiftlint`).
- **API Key RAWG.io** (https://rawg.io/apidocs).

### Menjalankan di Xcode
1. Buka `katalog-v2.xcodeproj` di Xcode.
2. Pastikan `APIConfig.apiKey` di `katalog-v2/Config/APIConfig.swift` sudah terisi API Key RAWG yang valid.
   > **Catatan Keamanan:** Jangan mengunggah API Key pribadi ke repositori publik. Ganti dengan placeholder atau pisahkan ke konfigurasi lokal sebelum melakukan *push*.
3. Pilih simulator iPhone lalu tekan **Run (`⌘R`)**.

### Menjalankan SwiftLint
Proyek sudah dilengkapi konfigurasi [`.swiftlint.yml`](.swiftlint.yml). Jalankan perintah berikut di root folder proyek:

```zsh
swiftlint lint --config .swiftlint.yml --strict
```
