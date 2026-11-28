import Testing
@testable import AtletCore

@Suite
struct MealMathTests {

    @Test func gramsPortionScalesLinearly() {
        #expect(MealMath.portion(per100: 250, grams: 150) == 375)
    }

    @Test func piecePortionIgnoresGrams() {
        #expect(MealMath.portion(per100: 70, grams: 0, isPiece: true, pieces: 2) == 140)
    }

    @Test func zeroGramsIsZero() {
        #expect(MealMath.portion(per100: 250, grams: 0) == 0)
    }
}
