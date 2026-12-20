#include <algorithm>
#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <memory>
#include <vector>
struct Object { double x=0, v=1; void update(double dt){x+=v*dt;} };
using Clock=std::chrono::steady_clock;
int main(){
 std::cout<<"N,objects_us,dense_us,ratio\n";
 for(int n:{100,1000,10000,100000}){
  std::vector<std::unique_ptr<Object>> objects;
  std::vector<double> x(n),v(n,1);
  for(int i=0;i<n;++i) objects.push_back(std::make_unique<Object>());
  auto a=[&]{for(auto& o:objects)o->update(0.016);};
  auto b=[&]{for(int i=0;i<n;++i)x[i]+=v[i]*0.016;};
  for(int i=0;i<20;++i){a();b();}
  std::vector<double> ta,tb;
  auto measure=[](auto& f){auto start=Clock::now();for(int i=0;i<200;++i)f();return std::chrono::duration<double,std::micro>(Clock::now()-start).count()/200;};
  for(int r=0;r<7;++r){if(r%2){tb.push_back(measure(b));ta.push_back(measure(a));}else{ta.push_back(measure(a));tb.push_back(measure(b));}}
  for(int i=0;i<n;++i)if(std::abs(objects[i]->x-x[i])>1e-9){std::cerr<<"Mismatch\n";return 1;}
  std::sort(ta.begin(),ta.end());std::sort(tb.begin(),tb.end());
  std::cout<<n<<','<<std::fixed<<std::setprecision(4)<<ta[3]<<','<<tb[3]<<','<<ta[3]/tb[3]<<'\n';
 }
}
