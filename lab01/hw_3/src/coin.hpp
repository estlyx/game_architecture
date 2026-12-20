#pragma once
#include <iostream>

// Объект игры. Пул отвечает за хранение и время жизни, монетка — за состояние.
struct Coin {
    inline static int live = 0;
    int id;
    int value;
    explicit Coin(int id_, int value_ = 1) : id(id_), value(value_) { ++live; }
    ~Coin() { --live; }
    Coin(const Coin&) = delete;
    Coin& operator=(const Coin&) = delete;
};
