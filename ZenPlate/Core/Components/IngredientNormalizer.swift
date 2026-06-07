import Foundation

/// Normalizes ingredient names so that spelling/case variants, diminutives,
/// and declension forms of the same ingredient are merged into one shopping-list entry.
///
/// Two-layer key architecture:
///   canonical()  — display name (synonym dict only, no stripping)
///   matchKey()   — aggregation stem (canonical → strip suffixes)
///
/// Matching order:
///   1. synonym dict  →  correct canonical form ("яєчко" → "яйце")
///   2. suffix strip  →  common stem for unknown forms ("яблука" → "яблук")
///   3. Levenshtein   →  fuzzy fallback for words not in the dict
enum IngredientNormalizer {

    // MARK: - Public API

    /// Human-readable canonical name shown in the shopping list.
    /// Uses synonym dict only — never strips (avoids "цибул", "яйц" etc.)
    static func canonical(_ raw: String) -> String {
        let s = raw.lowercased().trimmingCharacters(in: .whitespaces)
        return synonyms[s] ?? s
    }

    /// Internal stem used as the aggregation/comparison key.
    /// Applies synonym dict first, then suffix stripping.
    static func matchKey(_ raw: String) -> String {
        stripSuffixes(canonical(raw))
    }

    /// Dictionary key: "<matchKey>|<unit>".
    static func aggregationKey(name: String, unit: String) -> String {
        "\(matchKey(name))|\(unit.lowercased().trimmingCharacters(in: .whitespaces))"
    }

    /// True when two raw names should be treated as the same ingredient.
    static func areSimilar(_ a: String, _ b: String) -> Bool {
        if a.lowercased().trimmingCharacters(in: .whitespaces) ==
           b.lowercased().trimmingCharacters(in: .whitespaces) { return true }
        let ka = matchKey(a), kb = matchKey(b)
        if ka == kb { return true }
        // Different first character → almost certainly different ingredients
        guard ka.first == kb.first else { return false }
        let dist  = levenshtein(ka, kb)
        let maxLen = max(ka.count, kb.count)
        let minLen = min(ka.count, kb.count)
        // Very short stems: require exact match
        if minLen <= 2 { return dist == 0 }
        if minLen <= 4 { return dist <= 1 }
        // Longer stems: ratio-based (≤ 33 % of the longer stem)
        return Double(dist) / Double(maxLen) <= 0.33
    }

    // MARK: - Suffix stripping (Ukrainian noun endings)

    /// Strips the most common Ukrainian noun endings from a *canonical* form
    /// to produce a stable comparison stem.
    /// Suffixes are ordered longest-first to get the greediest match.
    private static func stripSuffixes(_ s: String) -> String {
        let suffixes: [String] = [
            // Diminutive / augmentative
            "ечка", "ечко", "єчко", "очка", "очко", "ичка", "инка", "инки",
            // Plural / genitive plural
            "ями", "ями", "ів", "ей",
            // Instrumental / locative
            "ою", "ею", "ом", "ем", "єм", "ам", "ям",
            // Dative / locative short
            "ці", "ні", "ті",
            // Single-char endings  (neuter -о last so we don't strip -ко, -що etc.)
            "а", "и", "і", "у", "ю", "е", "є", "о",
        ]
        for suffix in suffixes {
            if s.hasSuffix(suffix) {
                let stemCount = s.count - suffix.count
                if stemCount >= 3 {
                    return String(s.prefix(stemCount))
                }
            }
        }
        return s
    }

    // MARK: - Synonym dictionary
    // Maps every known variant → single correct canonical (display) name.

    static let synonyms: [String: String] = [

        // ── Яйця ──────────────────────────────────────────────
        "яєчко":  "яйце",
        "яєчка":  "яйце",
        "яєць":   "яйце",
        "яйця":   "яйце",
        "яйцем":  "яйце",
        "яйці":   "яйце",

        // ── Яблуко ────────────────────────────────────────────
        "ябко":    "яблуко",
        "ябка":    "яблуко",
        "яблука":  "яблуко",
        "яблук":   "яблуко",
        "яблуці":  "яблуко",
        "яблуком": "яблуко",
        "яблучко": "яблуко",
        "яблучка": "яблуко",

        // ── Молоко ────────────────────────────────────────────
        "молока":  "молоко",
        "молоком": "молоко",
        "молоці":  "молоко",

        // ── Борошно / мука ────────────────────────────────────
        "борошна":  "борошно",
        "борошном": "борошно",
        "мука":     "борошно",
        "муки":     "борошно",
        "мукою":    "борошно",

        // ── Цукор ─────────────────────────────────────────────
        "цукру":  "цукор",
        "цукром": "цукор",
        "цукрі":  "цукор",

        // ── Масло вершкове ────────────────────────────────────
        "масла":             "масло",
        "маслом":            "масло",
        "вершкового масла":  "вершкове масло",
        "масло вершкове":    "вершкове масло",

        // ── Олія ──────────────────────────────────────────────
        "олії":              "олія",
        "олією":             "олія",
        "олія соняшникова":  "соняшникова олія",
        "рослинна олія":     "рослинна олія",
        "олія рослинна":     "рослинна олія",

        // ── Сіль ──────────────────────────────────────────────
        "солі":  "сіль",
        "сіллю": "сіль",
        "солью": "сіль",

        // ── Часник ────────────────────────────────────────────
        "часника":          "часник",
        "часником":         "часник",
        "зубчик часнику":   "часник",
        "зубчики часнику":  "часник",
        "зубочок часнику":  "часник",

        // ── Цибуля ────────────────────────────────────────────
        "цибулі":    "цибуля",
        "цибулею":   "цибуля",
        "цибулина":  "цибуля",
        "цибулини":  "цибуля",
        "цибулинка": "цибуля",

        // ── Морква ────────────────────────────────────────────
        "моркви":   "морква",
        "морквою":  "морква",
        "морквина": "морква",
        "морквини": "морква",

        // ── Картопля ──────────────────────────────────────────
        "картоплі":    "картопля",
        "картоплею":   "картопля",
        "картоплина":  "картопля",
        "картоплини":  "картопля",

        // ── Помідор / томат ───────────────────────────────────
        "помідора":  "помідор",
        "помідори":  "помідор",
        "помідором": "помідор",
        "томат":     "помідор",
        "томати":    "помідор",
        "томата":    "помідор",
        "томату":    "помідор",
        "томатом":   "помідор",

        // ── Огірок ────────────────────────────────────────────
        "огірка":  "огірок",
        "огірки":  "огірок",
        "огірком": "огірок",

        // ── Курка ─────────────────────────────────────────────
        "курки":       "курка",
        "куркою":      "курка",
        "куриця":      "курка",
        "курятина":    "курка",
        "філе курки":  "куряче філе",
        "куряче філе": "куряче філе",

        // ── Вода ──────────────────────────────────────────────
        "води":  "вода",
        "водою": "вода",

        // ── Перець ────────────────────────────────────────────
        "перцю":  "перець",
        "перцем": "перець",
        "перці":  "перець",

        // ── Сир ───────────────────────────────────────────────
        "сиру":  "сир",
        "сиром": "сир",
        "сирі":  "сир",

        // ── Гриби ─────────────────────────────────────────────
        "гриба":       "гриб",
        "гриби":       "гриб",
        "грибів":      "гриб",
        "грибом":      "гриб",
        "грибами":     "гриб",
        "шампіньйон":  "печериця",
        "шампіньйони": "печериця",
        "печериці":    "печериця",
        "печерицями":  "печериця",

        // ── Бульйон ───────────────────────────────────────────
        "бульйону": "бульйон",
        "бульону":  "бульйон",

        // ── Вершки ────────────────────────────────────────────
        "вершків":  "вершки",
        "вершками": "вершки",

        // ── Кефір ─────────────────────────────────────────────
        "кефіру":  "кефір",
        "кефіром": "кефір",

        // ── Сметана ───────────────────────────────────────────
        "сметани":  "сметана",
        "сметаною": "сметана",

        // ── Банан ─────────────────────────────────────────────
        "банана":  "банан",
        "банани":  "банан",
        "бананом": "банан",
        "бананів": "банан",

        // ── Лимон ─────────────────────────────────────────────
        "лимона":  "лимон",
        "лимони":  "лимон",
        "лимоном": "лимон",
        "лимонів": "лимон",

        // ── Апельсин ──────────────────────────────────────────
        "апельсина":  "апельсин",
        "апельсини":  "апельсин",
        "апельсином": "апельсин",
    ]

    // MARK: - Levenshtein distance

    static func levenshtein(_ a: String, _ b: String) -> Int {
        let a = Array(a.unicodeScalars)
        let b = Array(b.unicodeScalars)
        guard !a.isEmpty else { return b.count }
        guard !b.isEmpty else { return a.count }
        var dp = Array(0...b.count)
        for i in 1...a.count {
            var prev = dp[0]
            dp[0] = i
            for j in 1...b.count {
                let temp = dp[j]
                dp[j] = a[i-1] == b[j-1] ? prev : 1 + min(prev, dp[j], dp[j-1])
                prev = temp
            }
        }
        return dp[b.count]
    }
}
