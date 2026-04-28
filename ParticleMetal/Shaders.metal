#include <metal_stdlib>
using namespace metal;

struct Particle {
    float2 position;
    float2 velocity;
    float4 color;
};

struct VertexOut {
    float4 position [[position]];
    float4 color;
    float pointSize [[point_size]];
};

// Генератор случайных чисел
uint rand(uint seed) {
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed;
}

// Вычислительный шейдер: обновление позиций
kernel void updateParticles(
    device Particle *particles [[buffer(0)]],
    constant float &deltaTime [[buffer(1)]],
    uint id [[thread_position_in_grid]]
) {
    particles[id].position += particles[id].velocity * deltaTime;
    
    if (particles[id].position.y < -1.2) {
        uint seed = id * 1103515245 + 12345;
        float randomX = (float)(rand(seed) % 2000) / 1000.0 - 1.0;
        particles[id].position = float2(randomX, 1.0);
        
        seed = id * 1103515245 + 54321;
        float randomVX = (float)(rand(seed) % 100) / 5000.0 - 0.01;
        particles[id].velocity = float2(randomVX, -0.5);
    }
}

// Вершинный шейдер: каждая частица = одна точка
vertex VertexOut vertexShader(
    uint vertexID [[vertex_id]],
    device const Particle *particles [[buffer(0)]],
    constant float2 &viewportSize [[buffer(1)]]
) {
    VertexOut out;
    
    float2 pos = particles[vertexID].position;
    out.position = float4(pos, 0.0, 1.0);
    out.color = particles[vertexID].color;
    out.pointSize = 10.0; // Размер точки в пикселях
    
    return out;
}

fragment float4 fragmentShader(VertexOut in [[stage_in]],
                               float2 pointCoord [[point_coord]]) {

    float2 center = float2(0.5, 0.5);
    float dist = distance(pointCoord, center);
    
    if (dist > 0.5) {
        discard_fragment();
    }
    
    float glow = 1.0 - smoothstep(0.2, 0.5, dist);
    
    return float4(in.color.rgb, glow);
}
