#include "runtime.hpp"
#include <iostream>
#include <iomanip>
#include <string>
int main(int argc,char**argv){std::string mode=argc>1?argv[1]:"fps";std::cout<<std::fixed<<std::setprecision(3);
if(mode=="fps"){for(int fps:{30,60,120}){double x=0;Clock clock;for(int i=0;i<fps;i++){double dt=clock.advance(1.0/fps);(void)dt;x+=2.0;}std::cout<<fps<<" FPS: "<<x<<" px\n";}}
else if(mode=="clock"){Clock c;c.scale=1.0;for(int i=0;i<4;i++){c.paused=false;auto g=c.advance(.25);std::cout<<c.real<<" real s, "<<c.game<<" game s, "<<120*c.game<<" px, delta="<<g<<"\n";}}
else if(mode=="fall"){for(int n:{1,10,100}){Body b;for(int i=0;i<n;i++)b.step(1.0/n,false);std::cout<<n<<" steps: "<<b.x<<" m; exact=5\n";}}
else if(mode=="loop"){Loop l;l.policy=Policy::All;for(int dt:{47,133,20}){int n=l.frame(dt);std::cout<<"dt="<<dt<<" steps="<<n<<" sim="<<l.sim<<" curr="<<l.curr<<" pending="<<l.pending<<" dropped="<<l.dropped<<" clipped="<<l.clipped<<" balance="<<l.balanced();if(l.can_interpolate())std::cout<<" alpha="<<double(l.pending)/l.h<<" render="<<l.render();else std::cout<<" render=undefined (debt)";std::cout<<"\n";}}
else if(mode=="load"){Loop l;l.policy=Policy::All;int dt=20,elapsed=0;for(int i=0;i<10;i++){elapsed+=dt;int n=l.frame(dt);int cost=5+n*25;std::cout<<"frame="<<i<<" dt="<<dt<<" steps="<<n<<" cost="<<cost<<" debt="<<l.pending<<" TPS_real="<<1000.0*l.steps/elapsed<<"\n";dt=std::max(20,cost);}}
else return 2;}
