// Needs extern "C" or we will get C++ name mangling occuring.
extern "C" __global__ void add_frog_to_image(cudaSurfaceObject_t out_surf, cudaTextureObject_t in_texture, uint w, uint h)
{
    // -> global invocation id
    uint x = blockIdx.x * blockDim.x + threadIdx.x;
    uint y = blockIdx.y * blockDim.y + threadIdx.y;

    float u = x / (float)w;
    float v = y / (float)h;

    float4 color = tex2DLod<float4>( in_texture, u, v, 0 );
    color.w = 1.0f;

    asm volatile(
        "sust.p.2d.v4.b32.trap [%0, {%1, %2}], {%3, %4, %5, %6};"
        :
        : "l"(out_surf),
          "r"(x), "r"(y),
          "f"(color.x), "f"(color.y), "f"(color.z), "f"(color.w)
        : "memory"
    );
}
