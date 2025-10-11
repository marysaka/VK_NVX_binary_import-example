#!/bin/bash

nvcc -O3 --cubin frog.cu 
nvdisasm frog.cubin > frog.cubin.disasm

glslang -V triangle.vert -o triangle.vert.spv
glslang -V triangle.frag -o triangle.frag.spv

gcc -std=c23 -O0 -ggdb3 main.c volk.c -lvulkan -lglfw -o vk_nvx_binary_import_example
