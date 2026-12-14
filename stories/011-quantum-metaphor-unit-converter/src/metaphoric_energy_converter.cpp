#include <iostream>
#include <iomanip>
#include "imaginative_distance_converter.hpp"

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

int main() {
    printEnergyConversion(1000.0, EnergyUnit::Joules);
    printEnergyConversion(250.0, EnergyUnit::Calories);
    printDistanceConversion(2.0);
    printDistanceConversion(10.0);
    return 0;
}
