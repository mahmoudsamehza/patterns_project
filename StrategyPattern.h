#pragma once

#include <iostream>
#include <string>
using namespace std;


class PricingStrategy {
public:
    virtual ~PricingStrategy() {}
    virtual double priceFee(int hours) = 0;
    virtual string getName() = 0;
};

class HourlyPricing : public PricingStrategy {
public:
    double priceFee(int hours) override { return hours * 20; }
    string getName() override { return "Hourly"; }
};

class DailyPricing : public PricingStrategy {
public:

    double priceFee(int hours) override {
        int days = (hours + 23) / 24;
        return days * 150;
    }
    string getName() override { return "Daily"; }
};

class VIPPricing : public PricingStrategy {
public:
    double priceFee(int hours) override { return hours * 50; }
    string getName() override { return "VIP"; }
};


class ParkingTicket {
private:
    PricingStrategy* strategy;
public:
    ParkingTicket(PricingStrategy* s) { strategy = s; }
    void setStrategy(PricingStrategy* s) { strategy = s; }
    double getFee(int hours) { return strategy->priceFee(hours); }
    string getPlanName() { return strategy->getName(); }
};
