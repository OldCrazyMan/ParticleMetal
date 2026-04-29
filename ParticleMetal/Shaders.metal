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

struct TouchPoint {
    float2 position;
    float force;
};

uint rand(uint seed) {
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed;
}

kernel void updateParticles(
    device Particle *particles [[buffer(0)]],
    constant float &deltaTime [[buffer(1)]],
    constant float &speedX [[buffer(2)]],
    constant float &speedY [[buffer(3)]],
    constant int &interactionMode [[buffer(4)]],
    constant TouchPoint *touches [[buffer(5)]],
    constant uint &touchCount [[buffer(6)]],
    uint id [[thread_position_in_grid]]
) {
    
    particles[id].position.x += speedX * deltaTime;
    particles[id].position.y += speedY * deltaTime;
    
    float forceX = 0.0;
    float forceY = 0.0;
    
    if (interactionMode == 1 || interactionMode == 2) {
        for (uint i = 0; i < touchCount; i++) {
            float2 touchPos = touches[i].position;
            float2 diff = particles[id].position - touchPos;
            float dist = length(diff);
            float radius = 0.20;
            
            if (dist < radius) {
                float strength = (1.0 - dist / radius) * 8.0;
                if (interactionMode == 1) { 
                    forceX += (diff.x / dist) * strength;
                    forceY += (diff.y / dist) * strength;
                } else if (interactionMode == 2) {
                    forceX -= (diff.x / dist) * strength;
                    forceY -= (diff.y / dist) * strength;
                }
            }
        }
    }
    
    particles[id].position.x += forceX * deltaTime;
    particles[id].position.y += forceY * deltaTime;
    
    if (particles[id].position.y < -1.0) {
        particles[id].position.y = 1.0;
        uint seed = id * 1103515245 + 12345;
        float randomX = (float)(rand(seed) % 2000) / 1000.0 - 1.0;
        particles[id].position.x = randomX;
    }
    
    if (particles[id].position.y > 1.0) {
        particles[id].position.y = -1.0;
        uint seed = id * 1103515245 + 12345;
        float randomX = (float)(rand(seed) % 2000) / 1000.0 - 1.0;
        particles[id].position.x = randomX;
    }
    
    if (particles[id].position.x < -1.0) {
        particles[id].position.x = 1.0;
    }
    
    if (particles[id].position.x > 1.0) {
        particles[id].position.x = -1.0;
    }
}

vertex VertexOut vertexShader(
    uint vertexID [[vertex_id]],
    device const Particle *particles [[buffer(0)]],
    constant float2 &viewportSize [[buffer(1)]]
) {
    VertexOut out;
    float2 pos = particles[vertexID].position;
    out.position = float4(pos, 0.0, 1.0);
    out.color = particles[vertexID].color;
    out.pointSize = 14.0;
    return out;
}

fragment float4 fragmentShader(VertexOut in [[stage_in]],
                               float2 pointCoord [[point_coord]],
                               constant int &shape [[buffer(0)]]) {
    if (shape == 1) { 
        float2 center = float2(0.5, 0.5);
        float dist = distance(pointCoord, center);
        if (dist > 0.5) {
            discard_fragment();
        }
        float glow = 1.0 - smoothstep(0.2, 0.5, dist);
        return float4(in.color.rgb, glow);
    } else {
        return in.color;
    }
}
