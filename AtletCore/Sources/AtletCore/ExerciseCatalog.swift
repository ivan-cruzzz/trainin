public struct ExerciseSeed: Sendable {
    public let name: String
    public let muscle: MuscleGroup
    public let equipment: EquipmentType
    public let hint: String
    public let stepKg: Double

    public init(name: String, muscle: MuscleGroup, equipment: EquipmentType, hint: String, stepKg: Double) {
        self.name = name
        self.muscle = muscle
        self.equipment = equipment
        self.hint = hint
        self.stepKg = stepKg
    }
}

/// Встроенная библиотека упражнений (спека §5): >= 50 записей, имена уникальны.
public enum ExerciseCatalog {

    public static let all: [ExerciseSeed] = [
        ExerciseSeed(name: "Приседания со штангой", muscle: .legs, equipment: .barbell, hint: "Спина нейтральна, колени идут за носки, глубина до параллели или ниже.", stepKg: 5),
        ExerciseSeed(name: "Жим штанги лёжа", muscle: .chest, equipment: .barbell, hint: "Лопатки сведены, гриф к низу груди, ноги упираются в пол.", stepKg: 2.5),
        ExerciseSeed(name: "Становая тяга на прямых ногах", muscle: .legs, equipment: .barbell, hint: "Спина прямая, тянем таз назад, чувствуем растяжение бицепса бедра.", stepKg: 5),
        ExerciseSeed(name: "Тяга штанги в наклоне", muscle: .back, equipment: .barbell, hint: "Корпус под 45 градусов, тянем гриф к низу живота, без рывков.", stepKg: 2.5),
        ExerciseSeed(name: "Жим штанги стоя над головой", muscle: .shoulders, equipment: .barbell, hint: "Живот и ягодицы напряжены, гриф над макушкой, не отклоняемся назад.", stepKg: 2.5),
        ExerciseSeed(name: "Жим штанги узким хватом", muscle: .arms, equipment: .barbell, hint: "Локти вдоль корпуса, гриф к низу груди.", stepKg: 2.5),
        ExerciseSeed(name: "Подъём штанги на бицепс", muscle: .arms, equipment: .barbell, hint: "Локти прижаты, корпус не раскачиваем.", stepKg: 2.5),
        ExerciseSeed(name: "Фронтальные приседания", muscle: .legs, equipment: .barbell, hint: "Гриф на дельтах, спина вертикальнее, чем в классике.", stepKg: 5),
        ExerciseSeed(name: "Румынская тяга", muscle: .legs, equipment: .barbell, hint: "Мягкие колени, наклон за счёт таза, гриф близко к ногам.", stepKg: 5),
        ExerciseSeed(name: "Тяга штанги к подбородку", muscle: .shoulders, equipment: .barbell, hint: "Хват чуть уже плеч, локти ведут вверх, до уровня груди.", stepKg: 2.5),
        ExerciseSeed(name: "Жим гантелей лёжа", muscle: .chest, equipment: .dumbbell, hint: "Гантели опускаем до растяжения груди, без столкновения вверху.", stepKg: 2),
        ExerciseSeed(name: "Жим гантелей над головой", muscle: .shoulders, equipment: .dumbbell, hint: "Сидя или стоя, спина прямая, гантели над головой в одной линии.", stepKg: 2),
        ExerciseSeed(name: "Тяга гантели одной рукой", muscle: .back, equipment: .dumbbell, hint: "Опора на скамью, тянем гантель к бедру, лопатку — к позвоночнику.", stepKg: 2),
        ExerciseSeed(name: "Разводка гантелей лёжа", muscle: .chest, equipment: .dumbbell, hint: "Лёгкий изгиб в локтях, опускаем до комфортного растяжения.", stepKg: 2),
        ExerciseSeed(name: "Махи гантелями в стороны", muscle: .shoulders, equipment: .dumbbell, hint: "Поднимаем до уровня плеч, без рывков, мизинцем чуть вверх.", stepKg: 2),
        ExerciseSeed(name: "Подъём гантелей на бицепс", muscle: .arms, equipment: .dumbbell, hint: "С супинацией: разворачиваем кисть к себе на подъёме.", stepKg: 2),
        ExerciseSeed(name: "Разгибание гантели из-за головы", muscle: .arms, equipment: .dumbbell, hint: "Локти смотрят вверх и близко к голове, работаем только в локте.", stepKg: 2),
        ExerciseSeed(name: "Выпады с гантелями", muscle: .legs, equipment: .dumbbell, hint: "Шаг широкий, переднее колено над стопой, туловище вертикально.", stepKg: 2),
        ExerciseSeed(name: "Болгарские выпады", muscle: .legs, equipment: .dumbbell, hint: "Задняя нога на скамье, вес на передней ноге.", stepKg: 2),
        ExerciseSeed(name: "Гоблет-присед", muscle: .legs, equipment: .dumbbell, hint: "Гантель у груди двумя руками, приседаем между стоп.", stepKg: 2),
        ExerciseSeed(name: "Тяга двух гантелей в наклоне", muscle: .back, equipment: .dumbbell, hint: "Наклон с опорой головой, тянем к бедру обе гантели.", stepKg: 2),
        ExerciseSeed(name: "Шраги с гантелями", muscle: .shoulders, equipment: .dumbbell, hint: "Плечи строго вверх, без вращения, пауза наверху.", stepKg: 2),
        ExerciseSeed(name: "Тяга верхнего блока к груди", muscle: .back, equipment: .cable, hint: "Грудь вперёд, тянем к верху груди, лопатки сходятся.", stepKg: 2.5),
        ExerciseSeed(name: "Тяга нижнего блока к поясу", muscle: .back, equipment: .cable, hint: "Спина прямая, тянем к животу, не отклоняясь далеко назад.", stepKg: 2.5),
        ExerciseSeed(name: "Разгибания на трицепс на блоке", muscle: .arms, equipment: .cable, hint: "Локти прижаты к корпусу, разгибаем полностью.", stepKg: 2.5),
        ExerciseSeed(name: "Тяга блока к лицу", muscle: .shoulders, equipment: .cable, hint: "Канат к лицу, локти в стороны, сводим лопатки.", stepKg: 2.5),
        ExerciseSeed(name: "Сведение рук в кроссовере", muscle: .chest, equipment: .cable, hint: "Сводим чуть ниже груди, задержка в сжатии.", stepKg: 2.5),
        ExerciseSeed(name: "Разгибание ног в тренажёре", muscle: .legs, equipment: .machine, hint: "Спина прижата, разгибаем до полного выпрямления, медленно опускаем.", stepKg: 2.5),
        ExerciseSeed(name: "Сгибание ног лёжа", muscle: .legs, equipment: .machine, hint: "Бёдра прижаты к скамье, сгибаем полностью.", stepKg: 2.5),
        ExerciseSeed(name: "Жим ногами в тренажёре", muscle: .legs, equipment: .machine, hint: "Пояс прижат, колени не заваливаются внутрь, стопы на ширине плеч.", stepKg: 10),
        ExerciseSeed(name: "Тяга в тренажёре Хаммер", muscle: .back, equipment: .machine, hint: "Грудь к упору, тянем ручки к бедру.", stepKg: 5),
        ExerciseSeed(name: "Жим в тренажёре над головой", muscle: .shoulders, equipment: .machine, hint: "Спина прижата к спинке, жмём вверх без блокировки локтей.", stepKg: 2.5),
        ExerciseSeed(name: "Сгибание рук в тренажёре на бицепс", muscle: .arms, equipment: .machine, hint: "Плечи зафиксированы, работаем только в локте.", stepKg: 2.5),
        ExerciseSeed(name: "Подъём на носки стоя в тренажёре", muscle: .legs, equipment: .machine, hint: "Полная амплитуда: вниз — растяжение, вверх — на носочки.", stepKg: 5),
        ExerciseSeed(name: "Т-тяга в тренажёре", muscle: .back, equipment: .machine, hint: "Корпус зафиксирован упором, тянем к груди.", stepKg: 2.5),
        ExerciseSeed(name: "Скручивания в тренажёре на пресс", muscle: .core, equipment: .machine, hint: "Скругляем позвоночник, не тянем руками.", stepKg: 2.5),
        ExerciseSeed(name: "Гиперэкстензия", muscle: .back, equipment: .bodyweight, hint: "Поднимаем корпус до линии тела, без переразгибания.", stepKg: 0),
        ExerciseSeed(name: "Отжимания от пола", muscle: .chest, equipment: .bodyweight, hint: "Тело в одну линию, опускаемся до лёгкого касания грудью.", stepKg: 0),
        ExerciseSeed(name: "Отжимания на брусьях", muscle: .chest, equipment: .bodyweight, hint: "Наклон вперёд акцентирует грудь, локти не размыкаются в стороны.", stepKg: 0),
        ExerciseSeed(name: "Подтягивания прямым хватом", muscle: .back, equipment: .bodyweight, hint: "Хват шире плеч, тянем грудью к перекладине.", stepKg: 0),
        ExerciseSeed(name: "Подтягивания обратным хватом", muscle: .arms, equipment: .bodyweight, hint: "Ладони к себе, локти вниз, работаем спиной и бицепсом.", stepKg: 0),
        ExerciseSeed(name: "Австралийские подтягивания", muscle: .back, equipment: .bodyweight, hint: "Низкая перекладина, тело в линию, тянем грудь к грифу.", stepKg: 0),
        ExerciseSeed(name: "Планка", muscle: .core, equipment: .bodyweight, hint: "Ягодицы и живот напряжены, таз не провисает. Прогрессия по секундам.", stepKg: 0),
        ExerciseSeed(name: "Скручивания лёжа", muscle: .core, equipment: .bodyweight, hint: "Отрываем лопатки за счёт пресса, руки не тянут шею.", stepKg: 0),
        ExerciseSeed(name: "Подъём ног в висе", muscle: .core, equipment: .bodyweight, hint: "Без раскачки, поднимаем ноги до горизонтали.", stepKg: 0),
        ExerciseSeed(name: "Приседания без веса", muscle: .legs, equipment: .bodyweight, hint: "Пятки прижаты, колени наружу.", stepKg: 0),
        ExerciseSeed(name: "Выпады без веса", muscle: .legs, equipment: .bodyweight, hint: "Шаг широкий, корпус вертикально.", stepKg: 0),
        ExerciseSeed(name: "Ягодичный мостик", muscle: .legs, equipment: .bodyweight, hint: "Сжимаем ягодицы наверху на секунду.", stepKg: 0),
        ExerciseSeed(name: "Обратные отжимания от скамьи", muscle: .arms, equipment: .bodyweight, hint: "Локти назад, не в стороны, до комфортной глубины.", stepKg: 0),
        ExerciseSeed(name: "Французский жим лёжа", muscle: .arms, equipment: .barbell, hint: "Гриф EZ-формы, локти неподвижно вверх, опускаем ко лбу.", stepKg: 2.5),
        ExerciseSeed(name: "Пуловер с гантелью лёжа", muscle: .chest, equipment: .dumbbell, hint: "Опускаем гантель за голову на слегка согнутых локтях.", stepKg: 2),
    ]
}
