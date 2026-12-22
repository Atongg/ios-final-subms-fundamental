import Foundation

enum DateFormatterHelper {
    private static let inputFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    private static let outputFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "id_ID")
        return formatter
    }()

    static func formatReleaseDate(_ rawDate: String?) -> String {
        guard let rawDate, !rawDate.isEmpty else {
            return "Belum diketahui"
        }
        guard let date = inputFormatter.date(from: rawDate) else {
            return rawDate
        }
        return outputFormatter.string(from: date)
    }
}
