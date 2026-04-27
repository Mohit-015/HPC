#include <iostream>
#include <vector>
#include <climits>
#include <cstdlib>
#include <ctime>
#include <omp.h>
using namespace std;

int main() {
    int n;
    cout << "Enter number of elements: ";
    cin >> n;

    vector<int> arr(n);
    srand(time(0));
    for (int i = 0; i < n; i++)
        arr[i] = rand() % 1000 + 1;

    long long sum = 0;
    int minVal = INT_MAX;
    int maxVal = INT_MIN;

    double t1 = omp_get_wtime();

    #pragma omp parallel for reduction(+:sum) reduction(min:minVal) reduction(max:maxVal)
    for (int i = 0; i < n; i++) {
        sum += arr[i];
        minVal = min(minVal, arr[i]);
        maxVal = max(maxVal, arr[i]);
    }

    double t2 = omp_get_wtime();

    double average = (double)sum / n;

    cout << "\nMin:     " << minVal;
    cout << "\nMax:     " << maxVal;
    cout << "\nSum:     " << sum;
    cout << "\nAverage: " << average;
    cout << "\nTime:    " << (t2 - t1) << " sec\n";

    return 0;
}