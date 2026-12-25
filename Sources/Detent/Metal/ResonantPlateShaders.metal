#include <metal_stdlib>
using namespace metal;

struct PlateUniforms {
    float2 resolution;
    float time;
    float fundamentalNorm;   // 0..1 mapped from 120..3600 Hz
    float inharmonicity;     // 0..1
    float decaySec;          // 0.01..0.35
    float warmth;            // 0..1
    float reduceMotion;      // 0 or 1
    float materialTint;      // 0=Aluminum, 1=Ceramic, 2=Brass, 3=Glass, 4=Walnut, 5=Steel
    float _pad;
    // Up to 4 simultaneous strikes: xy = normalized pos [0..1], z = age in seconds, w = intensity
    float4 strikes[4];
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

vertex VertexOut plateVertex(uint vid [[vertex_id]]) {
    float2 positions[4] = {
        float2(-1.0, -1.0),
        float2( 1.0, -1.0),
        float2(-1.0,  1.0),
        float2( 1.0,  1.0)
    };
    float2 uvs[4] = {
        float2(0.0, 1.0),
        float2(1.0, 1.0),
        float2(0.0, 0.0),
        float2(1.0, 0.0)
    };
    VertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    out.uv = uvs[vid];
    return out;
}

float hash21(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

fragment float4 plateFragment(VertexOut in [[stage_in]], constant PlateUniforms &u [[buffer(0)]]) {
    float2 uv = in.uv;
    float aspect = u.resolution.x / max(1.0, u.resolution.y);
    float2 p = (uv - 0.5) * float2(aspect, 1.0);
    float distCenter = length(p);

    // Bead-blasted dark anodized base with subtle per-material surface sheen
    int matIdx = int(round(u.materialTint)) % 6;
    float3 baseDark = float3(0.082, 0.081, 0.078);
    float3 baseRim  = float3(0.128, 0.125, 0.120);
    if (matIdx == 1) { // Kyoto Ceramic: subtle warm slate-porcelain depth
        baseDark = float3(0.090, 0.094, 0.098);
        baseRim  = float3(0.145, 0.148, 0.152);
    } else if (matIdx == 2) { // Leica Brass: warm machined bronze-brass sheen
        baseDark = float3(0.095, 0.084, 0.068);
        baseRim  = float3(0.155, 0.132, 0.098);
    } else if (matIdx == 3) { // Frosted Glass: cool optical borosilicate slate
        baseDark = float3(0.074, 0.088, 0.098);
        baseRim  = float3(0.122, 0.144, 0.160);
    } else if (matIdx == 4) { // Oiled Walnut: deep espresso hardwood
        baseDark = float3(0.092, 0.075, 0.064);
        baseRim  = float3(0.148, 0.118, 0.096);
    } else if (matIdx == 5) { // Spring Steel: cool gunmetal titanium
        baseDark = float3(0.078, 0.082, 0.088);
        baseRim  = float3(0.128, 0.135, 0.145);
    }
    float radialLight = smoothstep(0.95, 0.06, distCenter);
    float3 col = mix(baseDark, baseRim, radialLight * 0.78);

    // Subtle machined micro-grain (anodized texture)
    float grain = (hash21(floor(uv * u.resolution * 0.5)) - 0.5) * 0.018;
    col += grain;

    // Etched concentric reference rings (watchmaker / acoustic plate calibration)
    float plateR = 0.43;
    float ring1 = smoothstep(0.0024, 0.0006, abs(distCenter - plateR));
    float ring2 = smoothstep(0.0018, 0.0005, abs(distCenter - plateR * 0.66));
    float ring3 = smoothstep(0.0016, 0.0005, abs(distCenter - plateR * 0.33));
    float3 etchColor = float3(0.92, 0.89, 0.84);
    col = mix(col, etchColor, ring1 * 0.16 + ring2 * 0.09 + ring3 * 0.07);

    // Etched hairline crosshairs
    float crossX = smoothstep(0.0016, 0.0004, abs(p.y)) * smoothstep(plateR + 0.04, plateR - 0.02, abs(p.x));
    float crossY = smoothstep(0.0016, 0.0004, abs(p.x)) * smoothstep(plateR + 0.04, plateR - 0.02, abs(p.y));
    float centerGap = smoothstep(0.03, 0.06, distCenter);
    col = mix(col, etchColor, (crossX + crossY) * centerGap * 0.065);

    // Braun Vermilion + warm titanium wave colors
    float3 vermilion = float3(0.96, 0.34, 0.14);
    float3 warmGold  = float3(0.98, 0.82, 0.66);

    // Sum physical standing-wave ripples from up to 4 active strikes
    float waveSum = 0.0;
    float glowSum = 0.0;
    float waveFreq = mix(24.0, 52.0, u.fundamentalNorm);
    float waveSpeed = mix(0.85, 1.55, u.fundamentalNorm);

    for (int i = 0; i < 4; i++) {
        float4 s = u.strikes[i];
        float intensity = s.w;
        float age = s.z;
        if (intensity <= 0.001 || age < 0.0) continue;

        float2 sPos = (s.xy - 0.5) * float2(aspect, 1.0);
        float d = length(p - sPos);
        float effDecay = max(0.32, u.decaySec * 3.8);
        float timeEnv = exp(-age / effDecay) * intensity;
        if (timeEnv < 0.003) continue;

        if (u.reduceMotion > 0.5) {
            float staticRing = smoothstep(0.016, 0.0, abs(d - 0.14)) + smoothstep(0.014, 0.0, abs(d - 0.28)) * 0.6;
            waveSum += staticRing * timeEnv;
            glowSum += exp(-d * 10.0) * timeEnv * 0.75;
        } else {
            // Expanding acoustic wavefront + Chladni modal interference
            float wavefront = age * waveSpeed + 0.06;
            float frontMask = smoothstep(wavefront + 0.06, wavefront - 0.05, d);
            float radialAtten = exp(-d * (1.75 - 0.55 * u.warmth));

            float phase1 = d * waveFreq - age * 20.0;
            float mode1 = sin(phase1);
            float phase2 = d * waveFreq * (1.85 + 0.9 * u.inharmonicity) - age * 29.0;
            float mode2 = sin(phase2) * (0.40 + 0.35 * u.inharmonicity);

            // Angular nodal pattern (Chladni standing wave)
            float angle = atan2(p.y - sPos.y, p.x - sPos.x);
            float nodal = 0.78 + 0.22 * cos(angle * (3.0 + floor(u.inharmonicity * 4.0)));

            // Leading shockwave crest ring
            float leadingRing = exp(-pow((d - wavefront) * 26.0, 2.0)) * 0.85;

            float combined = ((mode1 + mode2) * 0.75 * nodal + leadingRing) * frontMask * radialAtten * timeEnv;
            waveSum += combined;

            // Crisp epicenter pulse
            float pin = exp(-d * 18.0) * exp(-age / 0.18) * intensity;
            glowSum += pin;
        }
    }

    // Map wave amplitude to luminous vermilion crests and subtle titanium troughs
    float crest = max(0.0, waveSum);
    float trough = max(0.0, -waveSum);
    col += vermilion * crest * 0.72;
    col += warmGold * pow(crest, 2.0) * 0.52;
    col += float3(0.32, 0.34, 0.38) * trough * 0.24;
    col += vermilion * glowSum * 1.05;
    col += warmGold * pow(glowSum, 2.0) * 0.65;

    // Subtle vignette inside plate bezel
    float vig = smoothstep(1.05, 0.35, distCenter);
    col *= mix(0.76, 1.0, vig);

    return float4(col, 1.0);
}
