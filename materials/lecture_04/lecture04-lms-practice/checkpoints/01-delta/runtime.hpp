#pragma once
#include <algorithm>
#include <stdexcept>
struct Clock { double real=0, game=0; double scale=1; bool paused=false; double advance(double dt){real+=dt; double g=paused?0:dt*scale; game+=g; return g;} };
struct Body { double x=0,v=0; void step(double h,bool semi){if(semi){v+=10*h;x+=v*h;}else{x+=v*h;v+=10*h;}} };
enum class Policy { All, Keep, Drop, Clamp };
struct Loop { int h=20,cap=3, pending=0,sim=0,dropped=0,clipped=0,input=0,steps=0; double prev=0,curr=0; Policy policy=Policy::Keep;
int frame(int dt){if(dt<0||h<=0||cap<=0)throw std::invalid_argument("invalid time"); input+=dt; if(policy==Policy::Clamp){int accepted=std::min(dt,h*cap);clipped+=dt-accepted;dt=accepted;} pending+=dt;int n=0;while(pending>=h&&(policy==Policy::All||n<cap)){pending-=h;sim+=h;++n;++steps;prev=curr;curr+=120.0*h/1000;}if(policy==Policy::Drop&&pending>=h){dropped+=pending;pending=0;}return n;}
bool can_interpolate()const{return pending<h;} double render()const{if(!can_interpolate())throw std::logic_error("debt");return prev+(curr-prev)*pending/h;} bool balanced()const{return input==sim+pending+dropped+clipped;} };
