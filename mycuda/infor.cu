#include <iostream>
#include <cuda_runtime.h>

void printCudaDeviceInfo(int device) {
    cudaDeviceProp deviceProp;
    cudaGetDeviceProperties(&deviceProp, device);

    std::cout << "Device " << device << " name: " << deviceProp.name << std::endl;
    std::cout << "Total global memory: " << deviceProp.totalGlobalMem / (1024 * 1024) << " MB" << std::endl;
    std::cout << "Multiprocessor count: " << deviceProp.multiProcessorCount << std::endl;
    // 计算流处理器（CUDA核心）数量
    int coresPerSM;
    switch (deviceProp.major) {
        case 2: // Fermi
            if (deviceProp.minor == 1) coresPerSM = 48;
            else coresPerSM = 32;
            break;
        case 3: // Kepler
            coresPerSM = 192;
            break;
        case 5: // Maxwell
            coresPerSM = 128;
            break;
        case 6: // Pascal
            if (deviceProp.minor == 1 || deviceProp.minor == 2) coresPerSM = 128;
            else if (deviceProp.minor == 0) coresPerSM = 64;
            break;
        case 7: // Volta and Turing
            if (deviceProp.minor == 0) coresPerSM = 64;
            else if (deviceProp.minor == 5) coresPerSM = 64;
            break;
        case 8: // Ampere
            if (deviceProp.minor == 0) coresPerSM = 64;
            else if (deviceProp.minor == 6) coresPerSM = 128;
            break;
        default:
            coresPerSM = -1;
    }
    if (coresPerSM != -1) {
        std::cout << "CUDA Cores: " << deviceProp.multiProcessorCount * coresPerSM << std::endl;
    } else {
        std::cout << "Unable to determine CUDA core count for this architecture." << std::endl;
    }
    std::cout << "Max threads per block: " << deviceProp.maxThreadsPerBlock << std::endl;
    std::cout << "Shared memory per block: " << deviceProp.sharedMemPerBlock / 1024 << " KB" << std::endl;
}

int main() {
    int deviceCount;
    cudaGetDeviceCount(&deviceCount);
    std::cout << "Number of CUDA devices: " << deviceCount << std::endl;

    for (int i = 0; i < deviceCount; ++i) {
        printCudaDeviceInfo(i);
    }

    return 0;
}