#ifndef HYDROCRAFT_WATER_GERSTNER_INCLUDED
#define HYDROCRAFT_WATER_GERSTNER_INCLUDED
#define HYDROCRAFT_MAX_WAVES 16
int _HydroWaveCount;
float _HydroWaterTime;
float4 _GerstnerWaveA[HYDROCRAFT_MAX_WAVES];
float4 _GerstnerWaveB[HYDROCRAFT_MAX_WAVES];
struct HydroWaveDisplacement
{
    float3 offset;
    float3 normal;
    float steepness;
};
HydroWaveDisplacement EvaluateHydroGerstnerWaves(float2 undisturbedXZ, float time, float shallowAttenuation, float vertexCellSize = 0.0)
{
    HydroWaveDisplacement result;
    result.offset = float3(0.0, 0.0, 0.0);
    result.normal = float3(0.0, 1.0, 0.0);
    result.steepness = 0.0;
    int count = min(_HydroWaveCount, HYDROCRAFT_MAX_WAVES);
    if (count <= 0 || shallowAttenuation <= 1e-5)
    {
        return result;
    }
    float atten = saturate(shallowAttenuation);
    float3 tangent = float3(1.0, 0.0, 0.0);
    float3 binormal = float3(0.0, 0.0, 1.0);
    [loop]
    for (int i = 0; i < count; i++)
    {
        float4 wa = _GerstnerWaveA[i];
        float4 wb = _GerstnerWaveB[i];
        float dx = wa.x;
        float dz = wa.y;
        float k = wa.z;
        float omega = wa.w;
        float nyquist = 1.0;
        if (vertexCellSize > 0.9)
        {
            float wavelength = 6.2831853 / max(0.001, k);
            nyquist = smoothstep(vertexCellSize * 2.2, vertexCellSize * 5.5, wavelength);
        }
        float a = wb.x * atten * nyquist;
        float h = wb.y * (atten * atten) * nyquist;
        float phase0 = wb.z;
        float phi = k * (dx * undisturbedXZ.x + dz * undisturbedXZ.y) - omega * time + phase0;
        float s, c;
        sincos(phi, s, c);
        result.offset.x -= dx * h * s;
        result.offset.y += a * c;
        result.offset.z -= dz * h * s;
        float kHc = k * h * c;
        float kAs = k * a * s;
        tangent.x -= dx * dx * kHc;
        tangent.y -= dx * kAs;
        tangent.z -= dx * dz * kHc;
        binormal.x -= dx * dz * kHc;
        binormal.y -= dz * kAs;
        binormal.z -= dz * dz * kHc;
    }
    result.normal = normalize(cross(binormal, tangent));
    float jacobian = tangent.x * binormal.z - tangent.z * binormal.x;
    result.steepness = max(0.0, 1.0 - jacobian);
    return result;
}
float3 EvaluateHydroGerstnerNormalAndSteepness(float2 undisturbedXZ, float time, float shallowAttenuation, out float steepness, int maxWaveCount = HYDROCRAFT_MAX_WAVES)
{
    steepness = 0.0;
    int count = min(_HydroWaveCount, HYDROCRAFT_MAX_WAVES);
    if (count <= 0 || maxWaveCount <= 0 || shallowAttenuation <= 1e-5)
    {
        return float3(0.0, 1.0, 0.0);
    }
    int startIdx = max(0, count - maxWaveCount);
    float atten = saturate(shallowAttenuation);
    float3 tangent = float3(1.0, 0.0, 0.0);
    float3 binormal = float3(0.0, 0.0, 1.0);
    [loop]
    for (int i = startIdx; i < count; i++)
    {
        float4 wa = _GerstnerWaveA[i];
        float4 wb = _GerstnerWaveB[i];
        float dx = wa.x;
        float dz = wa.y;
        float k = wa.z;
        float omega = wa.w;
        float a = wb.x * atten;
        float h = wb.y * (atten * atten);
        float phase0 = wb.z;
        float phi = k * (dx * undisturbedXZ.x + dz * undisturbedXZ.y) - omega * time + phase0;
        float s, c;
        sincos(phi, s, c);
        float kHc = k * h * c;
        float kAs = k * a * s;
        tangent.x -= dx * dx * kHc;
        tangent.y -= dx * kAs;
        tangent.z -= dx * dz * kHc;
        binormal.x -= dx * dz * kHc;
        binormal.y -= dz * kAs;
        binormal.z -= dz * dz * kHc;
    }
    float jacobian = tangent.x * binormal.z - tangent.z * binormal.x;
    steepness = max(0.0, 1.0 - jacobian);
    return normalize(cross(binormal, tangent));
}
#endif
