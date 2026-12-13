#include <iostream>
#include <iomanip>

// In this universe: 1 cup of coffee brewed ≈ 300,000 joules (rough estimate)
double joulesToCupsOfCoffee(double joules) {
    const double JOULES_PER_CUP = 300000.0;
    return joules / JOULES_PER_CUP;
}

int main() {
    double energy_joules = 1000.0;
    double cups = joulesToCupsOfCoffee(energy_joules);
    std::cout << std::fixed << std::setprecision(5);
    std::cout << energy_joules << " joules is roughly "
              << cups << " cups of coffee brewed (in a parallel universe).\n";
    return 0;
}
