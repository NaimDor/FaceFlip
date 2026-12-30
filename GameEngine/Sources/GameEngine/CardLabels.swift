/// Short card labels for a board, in the same order as `displayNames`.
///
/// A label is the first name. People who share a first name get a last
/// initial, or their full name if the initial does not tell them apart.
public func cardLabels(for displayNames: [String]) -> [String] {
    let words = displayNames.map { $0.split(whereSeparator: \.isWhitespace).map(String.init) }
    let firstNames = words.map { $0.first ?? "" }
    let withInitial = words.map { parts in
        guard parts.count > 1, let initial = parts.last?.first else { return parts.first ?? "" }
        return "\(parts[0]) \(initial)"
    }
    let firstNameCounts = counts(of: firstNames)
    let withInitialCounts = counts(of: withInitial)

    return words.indices.map { index in
        if firstNameCounts[firstNames[index].lowercased()] == 1 { return firstNames[index] }
        if withInitialCounts[withInitial[index].lowercased()] == 1 { return withInitial[index] }
        return words[index].joined(separator: " ")
    }
}

private func counts(of names: [String]) -> [String: Int] {
    names.reduce(into: [:]) { $0[$1.lowercased(), default: 0] += 1 }
}
