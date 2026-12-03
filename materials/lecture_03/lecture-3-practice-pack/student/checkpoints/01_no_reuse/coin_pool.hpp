#pragma once
#include "coin.hpp"
#include <array>
#include <cstddef>
#include <optional>

// Учебный пул типизированных объектов, а не универсальный аллокатор байтов.
// optional хранит Coin внутри слота: память есть до создания Coin.
// Пул владеет монетками. Указатель get() — временное заимствование.
template <std::size_t Capacity>
class CoinPool {
    static_assert(Capacity > 0);
    std::array<std::optional<Coin>, Capacity> slots_{};
    std::size_t active_ = 0;
    std::size_t next_ = 0; // Политика: выдаём каждый слот только один раз.
public:
    CoinPool() = default;
    CoinPool(const CoinPool&) = delete;
    CoinPool& operator=(const CoinPool&) = delete;

    std::optional<std::size_t> create(int id, int value = 1) {
        if (next_ == Capacity) return std::nullopt;
        const auto slot = next_++;
        slots_[slot].emplace(id, value);
        ++active_;
        return slot;
    }

    bool destroy(std::size_t slot) {
        if (slot >= Capacity || !slots_[slot]) return false;
        slots_[slot].reset(); // Деструктор Coin. Хранилище слота остаётся у пула.
        --active_;
        return true;
    }
    Coin* get(std::size_t slot) {
        if (slot >= Capacity || !slots_[slot]) return nullptr;
        return &*slots_[slot];
    }
    std::size_t active() const { return active_; }
    static constexpr std::size_t capacity() { return Capacity; }
    // Завершение жизни пула автоматически разрушает все оставшиеся Coin.
    // Индекс обозначает слот, а не вечную идентичность объекта! См. README.
};
