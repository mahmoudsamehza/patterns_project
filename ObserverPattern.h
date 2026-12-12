#pragma once

#include <iostream>
#include <string>
#include <vector>
#include <queue>
#include <algorithm>
using namespace std;


class Observer {
public:
    virtual ~Observer() {}
    virtual void update(int freeSlots) = 0;
};

class Subject {
public:
    virtual ~Subject() {}
    virtual void registerObserver(Observer* o) = 0;
    virtual void removeObserver(Observer* o) = 0;
    virtual void notifyObservers() = 0;
};

class ParkingLot : public Subject {
private:
    vector<Observer*> observers;
    int totalSlots;
    int freeSlots;
public:
    ParkingLot(int slots) {
        totalSlots = slots;
        freeSlots = slots;
    }

    void registerObserver(Observer* o) override { observers.push_back(o); }

    void removeObserver(Observer* o) override {
        observers.erase(remove(observers.begin(), observers.end(), o), observers.end());
    }

    void notifyObservers() override {
        for (Observer* o : observers)
            o->update(freeSlots);
    }

    bool carEnters() {
        if (freeSlots == 0) return false;
        freeSlots--;
        notifyObservers();
        return true;
    }

    void carLeaves() {
        if (freeSlots < totalSlots) freeSlots++;
        notifyObservers();
    }

    int getFreeSlots() { return freeSlots; }
};

class DisplayBoard : public Observer {
public:
    void update(int freeSlots) override {
        cout << "[Display Board] Free slots: " << freeSlots << endl;
    }
};

class WaitList : public Observer {
private:
    queue<string> cars;
public:
    void addCar(string plate) {
        cars.push(plate);
        cout << "[Wait List] " << plate << " added. Position: " << cars.size() << endl;
    }

    void update(int freeSlots) override {
        if (freeSlots > 0 && !cars.empty())
            cout << "[Wait List] A slot is free! " << cars.front() << " is next." << endl;
    }

    string popNext() {
        string plate = cars.front();
        cars.pop();
        return plate;
    }

    bool hasCar(string plate) {
        queue<string> temp = cars;
        while (!temp.empty()) {
            if (temp.front() == plate) return true;
            temp.pop();
        }
        return false;
    }

    int size() { return cars.size(); }
};
