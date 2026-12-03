#include "coin_pool.hpp"
#include <cassert>
#include <iostream>

int main() {
    std::cout << "Coin: " << sizeof(Coin) << " bytes; optional<Coin>: "
              << sizeof(std::optional<Coin>) << " bytes\n";
    {
        CoinPool<3> pool;
        std::cout << "Pool capacity=" << pool.capacity()
                  << ", object size=" << sizeof(pool) << " bytes\n";
        for (int id = 1; id <= 4; ++id) {
            auto slot = pool.create(id);
            if (slot) std::cout << "create coin " << id << " -> slot " << *slot << '\n';
            else std::cout << "create coin " << id << " -> FULL (expected)\n";
        }
        std::cout << "active=" << pool.active() << ", live=" << Coin::live << '\n';
        const auto* coin = pool.get(1);
        assert(coin);
        std::cout << "collect coin " << coin->id << " in slot 1\n";
        // После destroy() больше не используем заимствованный указатель.
        coin = nullptr;
        const bool removed = pool.destroy(1);
        std::cout << "destroy=" << removed << ", active=" << pool.active()
                  << ", live=" << Coin::live << '\n';
        auto replacement = pool.create(99, 5);
        if (replacement) std::cout << "create coin 99 -> slot " << *replacement
                                  << ", value=" << pool.get(*replacement)->value << '\n';
        else std::cout << "create coin 99 -> FULL: free slot was not reused\n";
        std::cout << "active=" << pool.active() << ", live=" << Coin::live << '\n';
    }
    std::cout << "after pool destruction: live=" << Coin::live << '\n';
    return Coin::live == 0 ? 0 : 1;
}
