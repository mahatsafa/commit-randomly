#include <iostream>
#include <iomanip>
#include "imaginative_distance_converter.hpp"
#include "metaphor_registry.hpp"

enum class EnergyUnit {
    Joules,
    Calories
};

const double JOULES_PER_CALORIE = 4.184;
const double JOULES_PER_CUP = 300000.0;

double joulesToCupsOfCoffee(double joules) {
    return joules / JOULES_PER_CUP;
}

double caloriesToJoules(double calories) {
    return calories * JOULES_PER_CALORIE;
}

double joulesToCalories(double joules) {
    return joules / JOULES_PER_CALORIE;
}

void printEnergyConversion(double value, EnergyUnit unit) {
    double joules = (unit == EnergyUnit::Calories) ? caloriesToJoules(value) : value;
    double calories = (unit == EnergyUnit::Joules) ? joulesToCalories(value) : value;
    double cups = joulesToCupsOfCoffee(joules);

    std::cout << std::fixed << std::setprecision(5);
    std::cout << "Input: " << value << (unit == EnergyUnit::Joules ? " joules" : " calories") << "\n"
              << "  Joules: " << joules << " J\n"
              << "  Calories: " << calories << " cal\n"
              << "  Metaphor: " << cups << " cups of coffee brewed\n\n";
}

void registerCustomMetaphors() {
    // 1 orange ≈ 0.15 kg (typical medium orange)
    Metaphor massToOranges;
    massToOranges.quantity = "mass";
    massToOranges.unitName = "kilograms";
    massToOranges.metaphorName = "oranges";
    massToOranges.converter = [](double kg) { return kg / 0.15; };
    massToOranges.description = "How many medium oranges (0.15 kg) would that mass be?";
    MetaphorRegistry::instance().registerMetaphor(massToOranges);

    // For demonstration, print all registered metaphors
    MetaphorRegistry::instance().printMetaphors();

    // Show an example conversion
    double inputKg = 3.0;
    const Metaphor* m = MetaphorRegistry::instance().findMetaphor("mass", "oranges");
    if (m) {
        double oranges = m->converter(inputKg);
        std::cout << std::setprecision(2) << std::fixed;
        std::cout << "Input: " << inputKg << " kilograms\n"
                  << "  Metaphor: " << oranges << " oranges\n\n";
    }
}

int main() {
    printEnergyConversion(1000.0, EnergyUnit::Joules);
    printEnergyConversion(250.0, EnergyUnit::Calories);
    printDistanceConversion(2.0);
    printDistanceConversion(10.0);

    registerCustomMetaphors();

    return 0;
}
