#ifndef METAPHOR_REGISTRY_HPP
#define METAPHOR_REGISTRY_HPP

#include <string>
#include <functional>
#include <vector>
#include <memory>
#include <iostream>

struct Metaphor {
    std::string quantity; // e.g. "mass"
    std::string metaphorName; // e.g. "oranges"
    std::string unitName; // e.g. "kilograms"
    std::function<double(double)> converter; // input in SI units
    std::string description; // optional
};

// Singleton registry for metaphors
class MetaphorRegistry {
public:
    static MetaphorRegistry& instance();

    void registerMetaphor(const Metaphor& metaphor);

    // find all for a physical quantity
    std::vector<Metaphor> getMetaphors(const std::string& quantity);

    // find by quantity + metaphor name, nullptr if not found
    const Metaphor* findMetaphor(const std::string& quantity, const std::string& metaphorName);

    void printMetaphors() const; // debug

private:
    MetaphorRegistry() = default;
    std::vector<Metaphor> metaphors;
};

#endif
