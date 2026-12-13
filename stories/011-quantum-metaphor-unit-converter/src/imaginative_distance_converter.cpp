#include "imaginative_distance_converter.hpp"
#include <iostream>
#include <iomanip>

double metersToAntSteps(double meters) {
    return meters / METERS_PER_ANT_STEP;
}

void printDistanceConversion(double meters) {
    double antSteps = metersToAntSteps(meters);

    std::cout << std::fixed << std::setprecision(2);
    std::cout << "Input: " << meters << " meters\n"
              << "  Metaphor: " << antSteps << " ant steps taken\n\n";
}
