cmake_minimum_required(VERSION 3.16)
project(SmartParking VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)
qt_standard_project_setup()

qt_add_executable(appSmartParking
    main.cpp
    ParkingBackend.h
    StrategyPattern.h
    DecoratorPattern.h
    ObserverPattern.h
)

qt_add_qml_module(appSmartParking
    URI SmartParking
    VERSION 1.0
    RESOURCE_PREFIX /
    QML_FILES Main.qml
)

target_link_libraries(appSmartParking PRIVATE Qt6::Quick)

# ObserverPattern.h uses "slots" as a variable name, which clashes with the Qt keyword
target_compile_definitions(appSmartParking PRIVATE QT_NO_KEYWORDS)

set_target_properties(appSmartParking PROPERTIES WIN32_EXECUTABLE TRUE)
