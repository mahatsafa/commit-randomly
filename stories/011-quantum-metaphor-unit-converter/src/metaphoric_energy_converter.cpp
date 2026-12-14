#include <iostream>
#include <iomanip>
#include <string>
#include <vector>
#include <limits>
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

    // Distance metaphors
    Metaphor distToAntSteps;
    distToAntSteps.quantity = "distance";
    distToAntSteps.unitName = "meters";
    distToAntSteps.metaphorName = "ant steps";
    distToAntSteps.converter = [](double meters) { return meters / METERS_PER_ANT_STEP; };
    distToAntSteps.description = "Roughly how many steps an ant would take to cover that distance.";
    MetaphorRegistry::instance().registerMetaphor(distToAntSteps);

    Metaphor distToBus;
    distToBus.quantity = "distance";
    distToBus.unitName = "meters";
    distToBus.metaphorName = "school bus lengths";
    distToBus.converter = [](double meters) { return meters / METERS_PER_SCHOOL_BUS; };
    distToBus.description = "How many school buses (12m) end-to-end to cover that distance.";
    MetaphorRegistry::instance().registerMetaphor(distToBus);

    // Energy metaphor
    Metaphor energyToCoffee;
    energyToCoffee.quantity = "energy";
    energyToCoffee.unitName = "joules";
    energyToCoffee.metaphorName = "cups of coffee brewed";
    energyToCoffee.converter = [](double joules) { return joules / JOULES_PER_CUP; };
    energyToCoffee.description = "How many cups of coffee could, in theory, be brewed with that energy.";
    MetaphorRegistry::instance().registerMetaphor(energyToCoffee);
}

// Utility: read double, retry on error
double promptDouble(const std::string& msg) {
    double val;
    while (true) {
        std::cout << msg;
        std::cin >> val;
        if (std::cin.fail()) {
            std::cin.clear();
            std::cin.ignore(10000, '\n');
            std::cout << "Please enter a valid number.\n";
        } else {
            std::cin.ignore(10000, '\n');
            return val;
        }
    }
}

// Utility: read int between min and max inclusive, retry on error
int promptInt(const std::string& msg, int min, int max) {
    int val;
    while (true) {
        std::cout << msg;
        std::cin >> val;
        if (std::cin.fail() || val < min || val > max) {
            std::cin.clear();
            std::cin.ignore(10000, '\n');
            std::cout << "Please enter a number between " << min << " and " << max << ".\n";
        } else {
            std::cin.ignore(10000, '\n');
            return val;
        }
    }
}

void showInteractiveConverter() {
    const std::vector<std::string> quantities = {"energy", "distance", "mass"};
    std::cout << "\nWelcome to the Quantum Metaphor Unit Converter!\n";
    std::cout << "Available physical quantities:\n";
    for (size_t i = 0; i < quantities.size(); ++i) {
        std::cout << "  [" << i+1 << "] " << quantities[i] << "\n";
    }
    int qidx = promptInt("Choose a quantity by number: ", 1, (int)quantities.size()) - 1;
    std::string chosenQuantity = quantities[qidx];

    auto metaphors = MetaphorRegistry::instance().getMetaphors(chosenQuantity);
    if (metaphors.empty()) {
        std::cout << "No metaphors are registered for this quantity.\n";
        return;
    }
    std::cout << "\nMetaphors for " << chosenQuantity << ":\n";
    for (size_t i = 0; i < metaphors.size(); ++i) {
        std::cout << "  [" << i+1 << "] " << metaphors[i].metaphorName;
        if (!metaphors[i].description.empty())
            std::cout << " - " << metaphors[i].description;
        std::cout << "\n";
    }
    int midx = promptInt("Choose a metaphor by number: ", 1, (int)metaphors.size()) - 1;

    std::string unit = metaphors[midx].unitName;
    double value = promptDouble("Enter your value in " + unit + ": ");

    // Special logic for energy: let user choose joule or calorie input, convert if needed
    if (chosenQuantity == "energy") {
        std::cout << "Input units:\n"
                  << "  [1] Joules\n"
                  << "  [2] Calories\n";
        int eunit = promptInt("Choose input unit: ", 1, 2);
        double joules = value;
        if (eunit == 2) {
            joules = caloriesToJoules(value);
        }
        double metaphorVal = metaphors[midx].converter(joules);
        std::cout << std::fixed << std::setprecision(3);
        std::cout << "\n" << value << (eunit==1?" J":" cal") << " is about "
                  << metaphorVal << " " << metaphors[midx].metaphorName << "\n";
        return;
    }

    // All others: just convert SI units
    double result = metaphors[midx].converter(value);
    std::cout << std::fixed << std::setprecision(3);
    std::cout << "\n" << value << " " << unit << " is about "
              << result << " " << metaphors[midx].metaphorName << "\n";
}

int main() {
    // Old demos
    printEnergyConversion(1000.0, EnergyUnit::Joules);
    printEnergyConversion(250.0, EnergyUnit::Calories);
    printDistanceConversion(2.0);
    printDistanceConversion(10.0);

    registerCustomMetaphors();

    // Now interactive!
    char again = 'y';
    while (again == 'y' || again == 'Y') {
        showInteractiveConverter();
        std::cout << "\nTry another? (y/n): ";
        std::cin >> again;
        std::cin.ignore(10000, '\n');
    }

    std::cout << "Goodbye!\n";
    return 0;
}
