#include "svdpi.h"
#include <onnxruntime_cxx_api.h>
#include <vector>
#include <random>
using namespace std;

Ort::Env* env_ptr = nullptr;
Ort::Session* session_ptr = nullptr;
Ort::MemoryInfo* mem_info_ptr = nullptr;

extern "C" void get_cvae_waveform(int data_byte, double* waveform_out) {
    if (!env_ptr) {
        env_ptr = new Ort::Env(ORT_LOGGING_LEVEL_WARNING, "CVAE_DPI");
        Ort::SessionOptions session_options;
        session_ptr = new Ort::Session(*env_ptr, "cvae_decoder.onnx", session_options);
        mem_info_ptr = new Ort::MemoryInfo(Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault));
    }

    random_device rd;
    mt19937 gen(rd());
    uniform_real_distribution<float> dist(-2.0f, 2.0f);

    vector<float> z_tensor(16);
    for(int i = 0; i < 16; i++) {
        z_tensor[i] = dist(gen);
    }

    vector<float> c_tensor(8, 0.0f);
    for(int i = 0; i < 8; i++) {
        c_tensor[i] = (data_byte >> i) & 1;
    }

    vector<int64_t> z_shape = {1, 16};
    vector<int64_t> c_shape = {1, 8};

    Ort::Value input_tensors[] = {
        Ort::Value::CreateTensor<float>(*mem_info_ptr, z_tensor.data(), z_tensor.size(), z_shape.data(), 2),
        Ort::Value::CreateTensor<float>(*mem_info_ptr, c_tensor.data(), c_tensor.size(), c_shape.data(), 2)
    };

    const char* input_names[] = {"z", "c"};
    const char* output_names[] = {"waveform"};

    auto output_tensors = session_ptr->Run(Ort::RunOptions{nullptr}, input_names, input_tensors, 2, output_names, 1);
    float* floatarr = output_tensors.front().GetTensorMutableData<float>();

    for(int i = 0; i < 640; i++) {
        waveform_out[i] = static_cast<double>(floatarr[i]);
    }
}