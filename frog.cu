
__device__ float4 o(float4 outcolor, float4 color, float2 coord, float x, float y, float sqr, float h, float w)
{
  float sqd = ( ( coord.x - x ) / w ) * ( ( coord.x - x ) / w ) + ( ( coord.y - y ) / h ) * ( ( coord.y - y ) / h );
  float a = 1.0 - min(max(sqd-sqr, 0.0),1.0);

  float4 us = make_float4((outcolor.x * (1-a)), (outcolor.y * (1-a)), (outcolor.z * (1-a)), (outcolor.w * (1-a)));

  float4 ret = (make_float4((color.x * a) + us.x, (color.y * a) + us.y, (color.z * a) + us.z, (color.w * a) + us.w));

  return ret;
}

__device__ float4 get_frog( float2 coord )
{
  float4 colg = make_float4( 0.46, 0.69, 0.33, 1 );
  float4 collg = make_float4( 0.77, 0.89, 0.70, 1 );
  float4 coldg = make_float4( 0.36, 0.56, 0.23, 1 );
  float4 colw = make_float4( 1.0, 1.0, 1.0, 1 );
  float4 colb = make_float4( 0.0, 0.0, 0.0, 1 );
  float4 outColor = make_float4( 0.0, 0.0, 0.0, 0.0 );

  outColor = o( outColor, colg, coord, 192.0, 165.0, 1280.0, 1.0, 1.0 );
  outColor = o( outColor, colg, coord, 320.0, 165.0, 1280.0, 1.0, 1.0 );
  outColor = o( outColor, colg, coord, 256.0, 256.0, 16384.0, 0.75, 1.0 );

  float alpha = outColor.w;

  outColor = o( outColor, collg, coord, 256.0, 365.0, 16384.0, 0.75, 1.25 );
  outColor = make_float4( outColor.x * alpha, outColor.y * alpha, outColor.z * alpha, outColor.w * alpha );

  outColor = o( outColor, colw, coord, 192.0, 165.0, 512.0, 1.0, 1.0 );
  outColor = o( outColor, colw, coord, 320.0, 165.0, 512.0, 1.0, 1.0 );
  outColor = o( outColor, colb, coord, 192.0, 165.0, 128.0, 1.0, 1.0 );
  outColor = o( outColor, colb, coord, 320.0, 165.0, 128.0, 1.0, 1.0 );
  
  outColor = o( outColor, coldg, coord, 224.0, 240.0, 64.0, 1.0, 1.0 );
  outColor = o( outColor, coldg, coord, 288.0, 240.0, 64.0, 1.0, 1.0 );
  
  return outColor;
}

// Needs extern "C" or we will get C++ name mangling occuring.
extern "C" __global__ void add_frog_to_image(cudaSurfaceObject_t out_surf, cudaTextureObject_t in_texture, uint w, uint h)
{
    // -> global invocation id
    uint x = blockIdx.x * blockDim.x + threadIdx.x;
    uint y = blockIdx.y * blockDim.y + threadIdx.y;

    float u = x / (float)w;
    float v = y / (float)h;

    if ( (x < w) && (y < h) )
    {
        float4 color = tex2DLod<float4>( in_texture, u, v, 0 );

        float4 frog = get_frog( make_float2( x - 385, y - 150 ) );

        color = make_float4( color.x * (1.0 - frog.w) + frog.x, color.y * (1.0 - frog.w) + frog.y, color.z * (1.0 - frog.w) + frog.z, color.w * (1.0 - frog.w) + frog.w );

        color.w = 1.0;

        // misyl: I was not able to get nvcc to generate sust.p (formatted),
        // only sust.d (unformatted) which doesn't seem to work at all
        // for these shared textures from Vulkan.
        //
        //uchar4 data = make_uchar4(
        //    static_cast<unsigned char>(color.x * 255.0f),
        //    static_cast<unsigned char>(color.y * 255.0f),
        //    static_cast<unsigned char>(color.z * 255.0f),
        //    static_cast<unsigned char>(color.w * 255.0f));
        //surf2Dwrite(data, out_surf, x * 4, y );

        asm volatile(
            "sust.p.2d.v4.b32.trap [%0, {%1, %2}], {%3, %4, %5, %6};"
            :
            : "l"(out_surf),
              "r"(x), "r"(y),
              "f"(color.x), "f"(color.y), "f"(color.z), "f"(color.w)
            : "memory"
        );
    }
}
