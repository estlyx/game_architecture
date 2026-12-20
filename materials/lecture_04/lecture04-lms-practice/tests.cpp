#include "runtime.hpp"
#include <cassert>
#include <cmath>
#include <iostream>
int main(){Clock c;c.scale=.5;c.advance(1);c.paused=true;c.advance(1);assert(c.real==2&&c.game==.5);Body a,b;a.step(1,false);b.step(1,true);assert(a.x==0&&b.x==10);for(auto policy:{Policy::All,Policy::Keep,Policy::Drop,Policy::Clamp}){Loop l;l.policy=policy;assert(l.frame(47)==2);assert(l.pending==7);assert(std::abs(l.render()-3.24)<1e-9);l.frame(133);assert(l.balanced());if(policy==Policy::Keep){assert(l.sim==100&&l.pending==80&&!l.can_interpolate());try{l.render();assert(false);}catch(const std::logic_error&){} }if(policy==Policy::Drop)assert(l.sim==100&&l.dropped==80&&l.pending==0);if(policy==Policy::Clamp)assert(l.sim==100&&l.clipped==73&&l.pending==7);if(policy==Policy::All)assert(l.sim==180&&l.pending==0);for(int i=0;i<1000;i++){l.frame(i%97);assert(l.balanced());}}std::cout<<"ALL CHECKS PASSED\n";}
