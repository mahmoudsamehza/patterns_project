#pragma once

#include <QObject>
#include <QString>
#include <QStringList>
#include <iostream>
#include <sstream>
#include <vector>
#include <algorithm>
#include "StrategyPattern.h"
#include "DecoratorPattern.h"
#include "ObserverPattern.h"
using namespace std;


class ParkingBackend : public QObject, public Observer {
    Q_OBJECT
    Q_PROPERTY(bool started READ started NOTIFY changed)
    Q_PROPERTY(int freeSlots READ freeSlots NOTIFY changed)
    Q_PROPERTY(int waiting READ waiting NOTIFY changed)
    Q_PROPERTY(QStringList parkedCars READ parkedCars NOTIFY changed)
    Q_PROPERTY(QString log READ log NOTIFY changed)

private:
    ParkingLot* lot = nullptr;
    DisplayBoard board;
    WaitList waitList;
    HourlyPricing hourly;
    DailyPricing daily;
    VIPPricing vip;
    vector<string> cars;
    int freeCount = 0;
    QString logText;


    stringstream buffer;
    streambuf* oldCout;

    void flushLog() {
        logText += QString::fromStdString(buffer.str());
        buffer.str("");
        buffer.clear();
        Q_EMIT changed();
    }

public:
    ParkingBackend() { oldCout = cout.rdbuf(buffer.rdbuf()); }

    ~ParkingBackend() {
        cout.rdbuf(oldCout);
        delete lot;
    }

    void update(int freeSlots) override {
        freeCount = freeSlots;
        Q_EMIT changed();
    }

    bool started() { return lot != nullptr; }
    int freeSlots() { return freeCount; }
    int waiting() { return waitList.size(); }
    QString log() { return logText; }

    QStringList parkedCars() {
        QStringList list;
        for (const string& plate : cars)
            list.append(QString::fromStdString(plate));
        return list;
    }

    Q_INVOKABLE void start(int numSlots) {
        if (lot != nullptr) return;
        lot = new ParkingLot(numSlots);
        lot->registerObserver(this);
        lot->registerObserver(&board);
        lot->registerObserver(&waitList);
        freeCount = numSlots;
        cout << "System started with " << numSlots << " slots." << endl;
        flushLog();
    }

    Q_INVOKABLE void parkCar(QString text) {
        string plate = text.trimmed().toStdString();
        if (lot == nullptr) {
            Q_EMIT message("Error", "Press Start first");
            return;
        }
        if (plate.empty()) {
            Q_EMIT message("Error", "Enter a car plate");
            return;
        }
        bool parked = find(cars.begin(), cars.end(), plate) != cars.end();
        if (parked || waitList.hasCar(plate)) {
            Q_EMIT message("Error", "this plate has been added already please try again");
            return;
        }

        if (lot->carEnters()) {
            cars.push_back(plate);
            cout << plate << " parked." << endl;
        } else {
            cout << "Parking is full." << endl;
            waitList.addCar(plate);
        }
        flushLog();
    }

    Q_INVOKABLE void leaveCar(int index, int hours, int plan, bool wash, bool ev, bool reserved) {
        if (lot == nullptr || index < 0 || index >= (int)cars.size()) {
            Q_EMIT message("Error", "Select a car from the parked list");
            return;
        }
        if (hours < 1) {
            Q_EMIT message("Error", "Hours must be at least 1");
            return;
        }

        ParkingTicket ticket(&hourly);
        if (plan == 1) ticket.setStrategy(&daily);
        else if (plan == 2) ticket.setStrategy(&vip);

        ParkingService* service = new BasicParking(ticket.getFee(hours));
        if (wash) service = new CarWash(service);
        if (ev) service = new EVCharging(service);
        if (reserved) service = new ReservedSlot(service);

        stringstream receipt;
        receipt << "Car: " << cars[index] << "\n"
                << "Hours: " << hours << "\n"
                << "Plan: " << ticket.getPlanName() << "\n"
                << "Services: " << service->getDescription() << "\n"
                << "Total: " << service->cost() << " EGP";
        delete service;

        cout << "\n--- Receipt ---\n" << receipt.str() << endl;
        cars.erase(cars.begin() + index);

        lot->carLeaves();

        if (waitList.size() > 0) {
            string next = waitList.popNext();
            lot->carEnters();
            cars.push_back(next);
            cout << next << " parked from the wait list." << endl;
        }
        cout << endl;
        flushLog();
        Q_EMIT message("Receipt", QString::fromStdString(receipt.str()));
    }

Q_SIGNALS:
    void changed();
    void message(QString title, QString text);
};
