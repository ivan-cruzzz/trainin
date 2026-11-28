/// Расчёт порции (спека §6.3): на 100 г либо на штуки.
public enum MealMath {

    public static func portion(per100: Double, grams: Double, isPiece: Bool = false, pieces: Double = 1) -> Double {
        isPiece ? per100 * pieces : per100 * grams / 100
    }
}
