class BmrCalculator
  FORMULAS = {
    'Миффлина – Сан Жеора' => :mifflin_jeora,
    'Харриса – Бенедикта' => :harris_benedict
  }.freeze

  def initialize
  end

  def calculate(patient, formula_name)
    formula = FORMULAS[formula_name]

    if formula
      send(formula, patient)
    else
      raise ArgumentError, "Невозможно рассчитать BMR, неверная формула #{formula_name}"
    end
  end

  def harris_benedict(patient)
    case patient[:gender]
    when 'Мужской'
      66.473 + (13.752 * patient[:weight]) + (5.003 * patient[:height]) - (6.755 * patient.age)
    when 'Женский'
      655.096 + (9.563 * patient[:weight]) + (1.85 * patient[:height]) - (4.679 * patient.age)
    end
  end

  def mifflin_jeora(patient)
    case patient[:gender]
    when 'Мужской'
      (10 * patient[:weight]) + (6.25 * patient[:height]) - (5 * patient.age) - 161
    when 'Женский'
      (10 * patient[:weight]) + (6.25 * patient[:height]) - (5 * patient.age) - 5
    end
  end
end