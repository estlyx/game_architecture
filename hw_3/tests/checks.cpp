#include "coin_pool.hpp"
#include <iostream>
#include <limits>
#include <cstdlib>
void check(bool ok, const char* name) {
    if (!ok) { std::cerr << "FAIL: " << name << '\n'; std::exit(1); }
    std::cout << "PASS: " << name << '\n';
}
int main() {
    check(Coin::live == 0, "initial lifetime counter");
    {
        CoinPool<3> p;
        check(p.active() == 0 && !p.get(0), "empty pool");
        auto a = p.create(10), b = p.create(20), c = p.create(30);
        check(a && b && c && *a != *b && *b != *c && *a != *c, "distinct occupied slots");
        check(!p.create(40) && p.active() == 3 && Coin::live == 3, "overflow preserves existing objects");
        check(p.get(*a)->id == 10 && p.get(*c)->id == 30, "values survive overflow");
        check(p.destroy(*b) && p.active() == 2 && Coin::live == 2, "destroy ends object lifetime");
        check(!p.get(*b) && !p.destroy(*b), "empty slot and repeated destroy");
        check(!p.get(3) && !p.destroy(3) && !p.get(std::numeric_limits<std::size_t>::max()), "bounds checks");
        auto d = p.create(99, 5);
        check(d && *d == *b && p.get(*d)->id == 99 && p.get(*d)->value == 5, "reuse reconstructs a new coin");
        check(p.get(*a)->id == 10 && p.get(*c)->id == 30, "neighbours unchanged after reuse");
    }
    check(Coin::live == 0, "pool destroys remaining objects");
    {
        CoinPool<1> p;
        for (int i = 0; i < 10000; ++i) {
            auto slot = p.create(i);
            if (!slot || !p.get(*slot) || p.get(*slot)->id != i || !p.destroy(*slot)) return 1;
        }
        check(p.active() == 0 && Coin::live == 0, "10000 create/destroy cycles, capacity 1");
    }
    std::cout << "ALL CHECKS PASSED\n";
}
