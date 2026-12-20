#include "loop/runtime.hpp"
#include <iostream>
#include <vector>
#include <string>
struct Coin {
 int end=5000, value=5, x=0;
 bool active=true;
 void step(int now,int ms,int hits,int& score){
  if(!active)return;
  x+=ms; // 1 unit/ms
  if(now>=end){active=false;return;}
  if(hits>0){score+=value;active=false;}
 }
};
struct World {
 // Dense component columns. IDs survive swap-and-pop.
 std::vector<int> id{3,5}, end{5000,9000}, value{5,1}, x{0,0};
 std::vector<int> sparse{-1,-1,-1,0,-1,1};
 int score=0;
 void erase(int i){
  int old=id[i];
  for(auto col:{&id,&end,&value,&x}){
   (*col)[i]=col->back();col->pop_back();
  }
  sparse[old]=-1;
  if(i<int(id.size())) sparse[id[i]]=i;
 }
 void step(int now,int ms,int hits){
  for(auto& pos:x)pos+=ms;
  int i=sparse[3]; // this fixture sends contacts only to entity 3
  if(i<0)return;
  // TODO: expire first, then consume contacts at most once.
  // Never read index i after erase(i). No structural change during traversal.
  (void)now;(void)hits;
 }
};
bool run(std::string name,int contact,int expected,bool paused){
 Clock clock; Loop loop; Coin coin; World w;int score=0;bool ok=true;
 auto frame=[&](int real,bool pause){
  clock.paused=pause;
  int dt=int(clock.advance(real)); // integral ms, scale=1
  int n=pause?0:loop.frame(dt);
  for(int j=0;j<n;++j){
   int t=loop.sim-(n-1-j)*loop.h;
   int hits=(t==contact||t==contact+20)?2:0;
   coin.step(t,loop.h,hits,score);w.step(t,loop.h,hits);
   int i=w.sparse[3];
   ok=ok&&score==w.score&&coin.active==(i>=0)&&
    (i<0||w.x.at(i)==coin.x)&&w.id.at(w.sparse[5])==5&&w.x.at(w.sparse[5])==t;
  }
  ok=ok&&loop.balanced()&&loop.input==clock.game;
  if(pause||real!=20||loop.sim==contact)
   std::cout<<name<<" real="<<clock.real<<" game="<<clock.game<<" steps="<<n
    <<" sim="<<loop.sim<<" pending="<<loop.pending<<" score="<<score<<"/"<<w.score<<"\n";
 };
 frame(47,false);frame(133,false);
 if(paused)frame(1000,true);
 frame(0,false);frame(0,false);
 while(loop.sim<5040)frame(20,false);
 ok=ok&&score==expected&&w.score==expected&&w.sparse[3]==-1&&
   w.sparse[5]==0&&w.id.size()==1&&clock.real==5040+(paused?1000:0);
 std::cout<<name<<(ok?" PASS":" FAIL")<<"\n";return ok;
}
int main(){
 bool ok=run("early",4980,5,true);
 ok=run("equal",5000,0,false)&&ok;
 ok=run("late",5020,0,false)&&ok;
 return ok?0:1;
}
