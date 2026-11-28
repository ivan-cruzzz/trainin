public enum OneRepMax {

    /// Оценка 1ПМ по Эпли: вес * (1 + повторы / 30).
    public static func epley(weightKg: Double, reps: Int) -> Double {
        guard weightKg > 0, reps > 0 else { return 0 }
        if reps == 1 { return weightKg }
        return weightKg * (1 + Double(reps) / 30)
    }
}
