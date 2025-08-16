#include<iostream>
#include<vector>
using namespace std;

int main()
{
     vector<int> v;
    for(int i=0;i<10;i++)
    {
        cout<<i<<endl;
        v.push_back(i);
        cout<<v[i]<<endl;
    }
}