#include "coin.hpp"
#include <array>
#include <memory>
int main() {
    {
        std::array<std::unique_ptr<Coin>, 3> coins;
        for (int i = 0; i < 3; ++i) coins[i] = std::make_unique<Coin>(i + 1);
        std::cout << "heap objects: live=" << Coin::live << '\n';
        coins[1].reset();
        std::cout << "after collection: live=" << Coin::live << '\n';
        coins[1] = std::make_unique<Coin>(99);
        std::cout << "new heap object: live=" << Coin::live << '\n';
    }
    std::cout << "after owners destruction: live=" << Coin::live << '\n';
    return Coin::live == 0 ? 0 : 1;
}
