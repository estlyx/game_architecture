#include <cassert>
#include <iostream>
#include <vector>
struct Coin { int value; bool collected=false; void collect(int& score){if(!collected){score+=value; collected=true;}} };
struct Reward { int value; };
struct State { bool collected=false; };
void collect(std::size_t id, const std::vector<Reward>& rewards, std::vector<State>& states, int& score){if(!states.at(id).collected){score+=rewards.at(id).value; states.at(id).collected=true;}}
int main(){int a=0,b=0; Coin coin{1}; std::vector<Reward> rewards{{1}}; std::vector<State> states(1); coin.collect(a); coin.collect(a); collect(0,rewards,states,b); collect(0,rewards,states,b); assert(a==1 && b==1); std::cout<<"PASS: score = "<<a<<", repeated contact ignored\n";}
