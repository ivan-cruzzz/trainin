/// Автопрогрессия по спеке §6.2: верх диапазона повторов -> +шаг;
/// недобор -> повтор веса; два недобора подряд -> разгрузка -10%.
public enum ProgressionService {

    public static func nextWeight(
        currentWeightKg: Double,
        startWeightKg: Double,
        stepKg: Double,
        repMax: Int,
        recentSessions: [Bool],
        minimumWeightKg: Double = 0
    ) -> ProgressionDecision {
        guard let latest = recentSessions.first else {
            return ProgressionDecision(action: .useStart, newWeightKg: startWeightKg)
        }
        if latest {
            return ProgressionDecision(action: .increase, newWeightKg: currentWeightKg + stepKg)
        }
        if recentSessions.count >= 2, recentSessions[1] == false {
            let raw = currentWeightKg * 0.9
            let rounded = (raw / 2.5).rounded() * 2.5
            return ProgressionDecision(action: .deload, newWeightKg: max(minimumWeightKg, rounded))
        }
        return ProgressionDecision(action: .repeatWeight, newWeightKg: currentWeightKg)
    }
}

public struct ProgressionDecision: Equatable, Sendable {
    public enum Action: Equatable, Sendable {
        case useStart, increase, repeatWeight, deload
    }

    public let action: Action
    public let newWeightKg: Double

    public init(action: Action, newWeightKg: Double) {
        self.action = action
        self.newWeightKg = newWeightKg
    }
}
