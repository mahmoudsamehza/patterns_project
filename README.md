# Smart Parking System

A parking lot manager built with C++ and Qt Quick for the Software Design Patterns course.
It tracks free slots, calculates the fee when a car leaves, lets the driver add extra services,
and keeps a wait list for when the lot is full.

## Patterns used

**Strategy** (StrategyPattern.h)
The fee type can be swapped at checkout without any if/else inside the pricing code.
- HourlyPricing: 20 EGP per hour
- DailyPricing: 150 EGP per day (a started day counts as a full day)
- VIPPricing: 50 EGP per hour
- ParkingTicket is the context that holds the chosen strategy.

**Decorator** (DecoratorPattern.h)
Extra services wrap the basic parking fee and add to the price and description.
- BasicParking is the base component.
- CarWash +60, EVCharging +80, ReservedSlot +30

**Observer** (ObserverPattern.h)
ParkingLot is the subject. When a car parks or leaves it notifies:
- DisplayBoard: prints the number of free slots
- WaitList: announces the next waiting car when a slot frees up
- ParkingBackend: updates the GUI

## Features

- Set the number of slots and start the lot
- Park a car by plate number (duplicate plates are rejected)
- Live lot view (green = free, red = taken)
- When the lot is full, new cars go to the wait list
- When a car leaves, the first waiting car is parked automatically
- Checkout with hours, fee type and extras, then a receipt is shown
- Activity log with all observer notifications

## Files

- StrategyPattern.h, DecoratorPattern.h, ObserverPattern.h: the three patterns
- ParkingBackend.h: connects the GUI to the pattern classes
- Main.qml: the GUI
- main.cpp: starts the app
- CMakeLists.txt: build setup

## How to run

You need Qt 6 with the MinGW 64-bit kit and Qt Creator.

1. Open Qt Creator, then File > Open File or Project and pick CMakeLists.txt.
2. Tick the Desktop Qt 6.x MinGW 64-bit kit and click Configure Project.
3. Press Ctrl+R (or the green Run button).

If you got this folder from someone else, delete the `build` and `.qtcreator` folders first.
They hold settings from the other PC and cause errors.
