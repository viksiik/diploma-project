import Foundation

struct OFFProduct: Identifiable, Hashable {
    let id: String
    let name: String
    let brand: String?
    let category: String?
    let imageURL: String?
}

enum OpenFoodFactsError: Error {
    case invalidURL, decoding, network(String)
}

@MainActor
final class OpenFoodFactsService {
    private let base = "https://world.openfoodfacts.org/cgi/search.pl"
    private let session = URLSession.shared

    func search(query: String, limit: Int = 10) async throws -> [OFFProduct] {
        guard var components = URLComponents(string: base) else {
            throw OpenFoodFactsError.invalidURL
        }
        components.queryItems = [
            .init(name: "search_terms", value: query),
            .init(name: "search_simple", value: "1"),
            .init(name: "action", value: "process"),
            .init(name: "json", value: "1"),
            .init(name: "page_size", value: String(limit)),
            .init(name: "lc", value: "uk"),
            .init(name: "fields",
                  value: "code,product_name,product_name_uk,brands,categories,image_small_url")
        ]
        guard let url = components.url else {
            throw OpenFoodFactsError.invalidURL
        }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw OpenFoodFactsError.network("Bad response")
        }

        let decoded = try JSONDecoder().decode(OFFResponse.self, from: data)
        return decoded.products.compactMap { p -> OFFProduct? in

            let name = p.productNameUk?.trimmingCharacters(in: .whitespaces).nilIfEmpty
                    ?? p.productName?.trimmingCharacters(in: .whitespaces).nilIfEmpty
            guard let safeName = name else { return nil }
            return OFFProduct(
                id: p.code ?? UUID().uuidString,
                name: safeName,
                brand: p.brands,
                category: p.categories?.split(separator: ",").first.map { String($0) },
                imageURL: p.imageSmallURL
            )
        }
    }
}

private struct OFFResponse: Decodable {
    let products: [OFFRawProduct]
}

private struct OFFRawProduct: Decodable {
    let code: String?
    let productName: String?
    let productNameUk: String?
    let brands: String?
    let categories: String?
    let imageSmallURL: String?

    enum CodingKeys: String, CodingKey {
        case code
        case productName     = "product_name"
        case productNameUk   = "product_name_uk"
        case brands
        case categories
        case imageSmallURL   = "image_small_url"
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
