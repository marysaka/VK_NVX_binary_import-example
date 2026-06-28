#!/bin/bash

export NVCC_CCBIN='g++-15'

nvcc --ptxas-options="-disable-optimizer-consts -uumn" --prec-div=false -O3 --gpu-architecture=all-major --fatbin frog.cu
cuobjdump --dump-sass frog.fatbin > frog.fatbin.disasm

glslang -V triangle.vert -o triangle.vert.spv
glslang -V triangle.frag -o triangle.frag.spv

gcc -std=c23 -O0 -ggdb3 main.c volk.c -lvulkan -lglfw -o vk_nvx_binary_import_example
