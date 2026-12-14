#include "metaphor_registry.hpp"

MetaphorRegistry& MetaphorRegistry::instance() {
    static MetaphorRegistry inst;
    return inst;
}

void MetaphorRegistry::registerMetaphor(const Metaphor& metaphor) {
    metaphors.push_back(metaphor);
}

std::vector<Metaphor> MetaphorRegistry::getMetaphors(const std::string& quantity) {
    std::vector<Metaphor> result;
    for (const auto& m : metaphors) {
        if (m.quantity == quantity) result.push_back(m);
    }
    return result;
}

const Metaphor* MetaphorRegistry::findMetaphor(const std::string& quantity, const std::string& metaphorName) {
    for (const auto& m : metaphors) {
        if (m.quantity == quantity && m.metaphorName == metaphorName) return &m;
    }
    return nullptr;
}

void MetaphorRegistry::printMetaphors() const {
    for (const auto& m : metaphors) {
        std::cout << m.quantity << " -> " << m.metaphorName
                  << " (" << m.unitName << ") : "
                  << m.description << std::endl;
    }
}
