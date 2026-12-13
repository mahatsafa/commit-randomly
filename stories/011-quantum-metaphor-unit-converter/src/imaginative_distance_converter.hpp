#ifndef IMAGINATIVE_DISTANCE_CONVERTER_HPP
#define IMAGINATIVE_DISTANCE_CONVERTER_HPP

const double METERS_PER_ANT_STEP = 0.008;
const double METERS_PER_SCHOOL_BUS = 12.0;

double metersToAntSteps(double meters);
double metersToSchoolBuses(double meters);
void printDistanceConversion(double meters);

#endif
