import Testing
import GameEngine

@Suite struct CardLabelTests {
    @Test func usesFirstNames() {
        #expect(cardLabels(for: ["Noa Levi", "Dan", " Maya  Bar "]) == ["Noa", "Dan", "Maya"])
    }

    @Test func addsLastInitialToSharedFirstNames() {
        #expect(cardLabels(for: ["Dan Cohen", "dan Levi", "Noa Levi"]) == ["Dan C", "dan L", "Noa"])
        #expect(cardLabels(for: ["נועה לוי", "נועה כהן"]) == ["נועה ל", "נועה כ"])
    }

    @Test func fallsBackToFullNameWhenInitialsMatch() {
        #expect(
            cardLabels(for: ["Dan Cohen", "Dan Carmi", "Dan Levi", "Dan"])
                == ["Dan Cohen", "Dan Carmi", "Dan L", "Dan"])
    }

    @Test func toleratesEmptyNames() {
        #expect(cardLabels(for: ["", "Dan"]) == ["", "Dan"])
        #expect(cardLabels(for: []) == [])
    }
}
