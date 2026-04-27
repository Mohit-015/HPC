#include <iostream>
#include <cstdlib>
#include <ctime>
#include <cuda_runtime.h>
using namespace std;

// CUDA Kernel for vector addition
__global__ void vectorAdd(int* A, int* B, int* C, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n)
        C[i] = A[i] + B[i];
}

// Sequential vector addition
void sequentialAdd(int* A, int* B, int* C, int n) {
    for (int i = 0; i < n; i++)
        C[i] = A[i] + B[i];
}

int main() {
    int n;
    cout << "Enter vector size: ";
    cin >> n;

    // Host arrays
    int *A = new int[n];
    int *B = new int[n];
    int *C_seq = new int[n];
    int *C_par = new int[n];

    // Fill random values
    srand(time(0));
    for (int i = 0; i < n; i++) {
        A[i] = rand() % 100;
        B[i] = rand() % 100;
    }

    // ---------- Sequential ----------
    clock_t t1 = clock();
    sequentialAdd(A, B, C_seq, n);
    clock_t t2 = clock();
    cout << "\nSequential Time: " << (double)(t2 - t1) / CLOCKS_PER_SEC << " sec";

    // ---------- Parallel (CUDA) ----------
    int *d_A, *d_B, *d_C;

    cudaMalloc(&d_A, n * sizeof(int));
    cudaMalloc(&d_B, n * sizeof(int));
    cudaMalloc(&d_C, n * sizeof(int));

    cudaMemcpy(d_A, A, n * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, n * sizeof(int), cudaMemcpyHostToDevice);

    int blockSize = 256;
    int gridSize = (n + blockSize - 1) / blockSize;

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    vectorAdd<<<gridSize, blockSize>>>(d_A, d_B, d_C, n);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float ms = 0;
    cudaEventElapsedTime(&ms, start, stop);

    cudaMemcpy(C_par, d_C, n * sizeof(int), cudaMemcpyDeviceToHost);

    cout << "\nParallel (CUDA) Time: " << ms / 1000.0 << " sec";

    // Verify
    bool correct = true;
    for (int i = 0; i < n; i++) {
        if (C_seq[i] != C_par[i]) { correct = false; break; }
    }
    cout << "\nResults Match: " << (correct ? "Yes" : "No") << endl;

    // Cleanup
    cudaFree(d_A); cudaFree(d_B); cudaFree(d_C);
    delete[] A; delete[] B; delete[] C_seq; delete[] C_par;

    return 0;
}