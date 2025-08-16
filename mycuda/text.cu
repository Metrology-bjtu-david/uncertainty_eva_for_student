#include <cuda_runtime.h>
#include <stdio.h>
#include <iostream>
#include <random>
#include <chrono>




   
// Kernel function to perform vector addition
__global__ void add(int n, float *x, float *y, float *result) {
    int index = threadIdx.x + blockIdx.x * blockDim.x;
    if (index < n) {
        result[index] = x[index] + y[index];
        
    }
}

int main() {
    for(int i=0;i<5;i++)
    {
    int n = 60000000;
    size_t size = n * sizeof(float);

     // 创建一个随机数生成器引擎
    std::random_device rd;  // 用于获取随机种子
    std::mt19937 gen(rd()); // 使用Mersenne Twister算法

    // 创建一个均匀分布的整数生成器
    std::uniform_int_distribution<> dis(-100, 100); // 生成-100到100之间的整数

     // 记录开始时间
    auto start1 = std::chrono::high_resolution_clock::now();

    cudaEvent_t start, stop;
    // Record the start event
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // Allocate memory on host
    float *h_x = new float[size];
    float *h_y = (float*)malloc(size);
    float *h_result = (float*)malloc(size);

    // Initialize host arrays
    for (int i = 0; i < n; i++) {
        h_x[i] = dis(gen);
        h_y[i] = dis(gen) * 2;
    }

    // Allocate memory on device
    float *d_x, *d_y, *d_result;
    cudaMalloc(&d_x, size);
    cudaMalloc(&d_y, size);
    cudaMalloc(&d_result, size);

    // Copy data from host to device
    cudaMemcpy(d_x, h_x, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_y, h_y, size, cudaMemcpyHostToDevice);

    // Define grid and block sizes
    int threadsPerBlock = 192;
    int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;

   // 记录开始时间
    cudaEventRecord(start, 0);
    // Launch kernel
    add<<<blocksPerGrid, threadsPerBlock>>>(n, d_x, d_y, d_result);

    // Copy result back to host
    cudaMemcpy(h_result, d_result, size, cudaMemcpyDeviceToHost);

    // 记录结束时间
    cudaEventRecord(stop, 0);
    // 等待事件完成
    cudaEventSynchronize(stop);
    // 计算执行时间
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    std::cout << "Time: " << milliseconds << " ms" << std::endl;

    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    auto end1 = std::chrono::high_resolution_clock::now();

    // 计算时间差
    std::chrono::duration<double> elapsed = end1 - start1;

    // 输出结果
    std::cout << "Elapsed time: " << elapsed.count() << " seconds" << std::endl;

    FILE *file = fopen("result.txt", "a");
    if (file == NULL) {
        perror("无法打开文件");
        return 1;
    }
    std::cout << "result.txt" << std::endl;
    // Verify the result
    for (int i = 0; i < n; i++) {
        
        fprintf(file, "%f\n", h_result[i]);
        if (h_result[i] != h_x[i] + h_y[i]) {
            printf("Error at element %d: %f + %f != %f\n", i, h_x[i], h_y[i], h_result[i]);
            return 1;
        }
    }

    printf("Vector addition completed successfully!\n");
    fclose(file);
    // Free device memory
    cudaFree(d_x);
    cudaFree(d_y);
    cudaFree(d_result);

    // Free host memory
    delete[] h_x;
    free(h_y);
    free(h_result);


       // 记录结束时间
    auto end2 = std::chrono::high_resolution_clock::now();

    // 计算时间差
    std::chrono::duration<double> elapsed2 = end2- start1;

    // 输出结果
    std::cout << "total Elapsed time: " << elapsed2.count() << " seconds" << std::endl;
    }

   
    return 0;
}