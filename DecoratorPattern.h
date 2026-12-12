#pragma once

#include <iostream>
#include <string>
using namespace std;


class ParkingService {
protected:
    string description = "Unknown service";
public:
    virtual ~ParkingService() {}
    virtual string getDescription() { return description; }
    virtual double cost() = 0;
};

class BasicParking : public ParkingService {
private:
    double fee;
public:
    BasicParking(double parkingFee) {
        fee = parkingFee;
        description = "Parking";
    }
    double cost() override { return fee; }
};

class ServiceDecorator : public ParkingService {
protected:
    ParkingService* service;
public:
    ServiceDecorator(ParkingService* s) { service = s; }
    ~ServiceDecorator() { delete service; }   // owns the wrapped object
};

class CarWash : public ServiceDecorator {
public:
    CarWash(ParkingService* s) : ServiceDecorator(s) {}
    string getDescription() override { return service->getDescription() + ", Car Wash"; }
    double cost() override { return service->cost() + 60; }
};

class EVCharging : public ServiceDecorator {
public:
    EVCharging(ParkingService* s) : ServiceDecorator(s) {}
    string getDescription() override { return service->getDescription() + ", EV Charging"; }
    double cost() override { return service->cost() + 80; }
};

class ReservedSlot : public ServiceDecorator {
public:
    ReservedSlot(ParkingService* s) : ServiceDecorator(s) {}
    string getDescription() override { return service->getDescription() + ", Reserved Slot"; }
    double cost() override { return service->cost() + 30; }
};
