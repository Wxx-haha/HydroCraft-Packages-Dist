Shader "HydroCraft/URP/WaterSurface"
{
    Properties
    {
        [Header(Optical Absorption)]
        _ShallowColor ("Shallow Color", Color) = (0.06, 0.42, 0.48, 1.0)
        _DeepColor ("Deep Color", Color) = (0.01, 0.08, 0.17, 1.0)
        _AbsorptionCoefficients ("Beer-Lambert Absorption RGB", Vector) = (0.42, 0.14, 0.06, 0.0)
        _OpticalDepthScale ("Optical Depth Scale", Float) = 12.0
        [Header(Subsurface Scattering)]
        _SubsurfaceColor ("Subsurface Color", Color) = (0.05, 0.58, 0.55, 1.0)
        _SubsurfaceIntensity ("Subsurface Intensity", Range(0, 3)) = 0.85
        [Header(Surface Optics and Detail Normals)]
        _Smoothness ("Smoothness", Range(0.1, 0.99)) = 0.92
        _FresnelPower ("Fresnel Power", Range(1, 10)) = 5.0
        _RefractionStrength ("Refraction Strength", Range(0, 0.25)) = 0.045
        _MicroRippleStrength ("Micro Ripple Strength", Range(0, 1.5)) = 0.42
        _MicroRippleScale ("Micro Ripple Scale", Range(0.05, 4)) = 0.45
        [NoScaleOffset] _DetailNormalMap ("Detail Normal Map", 2D) = "bump" {}
        _DetailNormalParams ("TilingA, TilingB, Speed, HasTex", Vector) = (0.075, 0.19, 0.65, 0.0)
        [Header(Foam and Coastal Surf)]
        _FoamColor ("Foam Color", Color) = (0.92, 0.95, 0.97, 1.0)
        [NoScaleOffset] _FoamTex ("Foam Mask Texture", 2D) = "white" {}
        _FoamParams ("FoamTiling, ShoreFreq, ShoreSpeed, HasTex", Vector) = (0.16, 2.4, 1.6, 0.0)
        _CrestFoamThreshold ("Crest Foam Threshold", Range(0.05, 1.5)) = 0.42
        _CrestFoamIntensity ("Crest Foam Intensity", Range(0, 2)) = 0.9
        _ShoreFoamDistance ("Shore Foam Distance", Range(0, 6)) = 1.6
        [Header(Planar Reflection)]
        [NoScaleOffset] _HydroPlanarReflectionTex ("Planar Reflection RT", 2D) = "black" {}
        _HydroPlanarReflectionParams ("HasPlanar, Strength, Distortion, 0", Vector) = (0.0, 0.85, 0.05, 0.0)
        [Header(Seabed Bathymetry)]
        [NoScaleOffset] _HydroSeabedHeightTex ("Baked Seabed Heightmap (RFloat)", 2D) = "black" {}
        _HydroSeabedBounds ("MinX, MinZ, InvSizeX, InvSizeZ", Vector) = (0, 0, 0, 0)
        _HydroSeabedParams ("HasSeabed, ShallowAttenDepth, FallbackDepth, 0", Vector) = (0.0, 6.0, 40.0, 0.0)
        [Header(FlowMap Field)]
        [NoScaleOffset] _HydroFlowMapTex ("RG FlowMap Texture", 2D) = "gray" {}
        _HydroFlowMapBounds ("MinX, MinZ, InvSizeX, InvSizeZ", Vector) = (0, 0, 0, 0)
        _HydroFlowMapParams ("HasFlowMap, MaxSpeed, 0, 0", Vector) = (0.0, 4.0, 0.0, 0.0)
        [Header(Dynamic Ripples and Boat Wakes)]
        [NoScaleOffset] _HydroInteractionTex ("Interaction Ripple & Wake RT", 2D) = "black" {}
        _HydroInteractionBounds ("MinX, MinZ, InvSizeX, InvSizeZ", Vector) = (0, 0, 0, 0)
        _HydroInteractionParams ("HasInter, DispScale, NormalStr, FoamInt", Vector) = (0.0, 0.45, 1.45, 1.15)
        [Header(Hull Mask Stencil)]
        _HydroHullMaskStencilRef ("Hull Mask Stencil Ref", Int) = 64
        [Header(Underwater)]
        _UnderwaterFogColor ("Underwater Fog Color", Color) = (0.02, 0.16, 0.26, 1.0)
        _UnderwaterFogDensity ("Underwater Fog Density", Float) = 0.045
        [Header(Quality Tier and Rain Ripples)]
        _HydroQualityParams ("QualityTier, MaxFragWaves, EnableRefraction, RainIntensity", Vector) = (0.0, 16.0, 1.0, 0.0)
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
            "Queue" = "Transparent-100"
            "IgnoreProjector" = "True"
        }
        Pass
        {
            Name "HydroCraftWaterForward"
            Tags { "LightMode" = "UniversalForward" }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite On
            Cull Off
            Stencil
            {
                Ref [_HydroHullMaskStencilRef]
                ReadMask [_HydroHullMaskStencilRef]
                Comp NotEqual
            }
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile _ _FORWARD_PLUS
            #pragma multi_compile _ _REFLECTION_PROBE_BLENDING
            #pragma multi_compile _ _REFLECTION_PROBE_BOX_PROJECTION
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"
            #include "WaterGerstner.hlsl"
            TEXTURE2D(_DetailNormalMap);
            SAMPLER(sampler_DetailNormalMap);
            TEXTURE2D(_FoamTex);
            SAMPLER(sampler_FoamTex);
            TEXTURE2D(_HydroPlanarReflectionTex);
            SAMPLER(sampler_HydroPlanarReflectionTex);
            TEXTURE2D(_HydroSeabedHeightTex);
            SAMPLER(sampler_HydroSeabedHeightTex);
            TEXTURE2D(_HydroFlowMapTex);
            SAMPLER(sampler_HydroFlowMapTex);
            TEXTURE2D(_HydroInteractionTex);
            SAMPLER(sampler_HydroInteractionTex);
            float4 _HydroInteractionTex_TexelSize;
            float4 _HydroClipmapOriginXZ;
            float _HydroBaseWaterLevel;
            float4 _HydroFlowVelocity;
            float4 _ShallowColor;
            float4 _DeepColor;
            float4 _AbsorptionCoefficients;
            float _OpticalDepthScale;
            float4 _SubsurfaceColor;
            float _SubsurfaceIntensity;
            float _Smoothness;
            float _FresnelPower;
            float _RefractionStrength;
            float _MicroRippleStrength;
            float _MicroRippleScale;
            float4 _DetailNormalParams;
            float4 _FoamColor;
            float4 _FoamParams;
            float _CrestFoamThreshold;
            float _CrestFoamIntensity;
            float _ShoreFoamDistance;
            float4 _HydroPlanarReflectionParams;
            float4 _HydroSeabedBounds;
            float4 _HydroSeabedParams;
            float4 _HydroFlowMapBounds;
            float4 _HydroFlowMapParams;
            int _HydroFlowZoneCount;
            float4 _HydroFlowZonePosSize[32];
            float4 _HydroFlowZoneDirType[32];
            float4 _HydroFlowZoneStrength[32];
            int _HydroRainZoneCount;
            float4 _HydroRainZonePosSize[8];
            float4 _HydroRainZoneRotParams[8];
            float4 _HydroInteractionBounds;
            float4 _HydroInteractionParams;
            float4 _UnderwaterFogColor;
            float _UnderwaterFogDensity;
            float4 _HydroQualityParams;
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
                float4 screenPos : TEXCOORD2;
                float3 waveInfo : TEXCOORD3;
                float3 undisturbedXZFog : TEXCOORD4;
                UNITY_VERTEX_OUTPUT_STEREO
            };
            void SampleBakedSeabed(float2 worldXZ, out float stillWaterDepth, out float shallowAttenuation, out float hasValidBaked)
            {
                float fallbackDepth = max(0.1, _HydroSeabedParams.z);
                stillWaterDepth = fallbackDepth;
                shallowAttenuation = 1.0;
                hasValidBaked = 0.0;
                if (_HydroSeabedParams.x < 0.5)
                {
                    return;
                }
                float2 uv = (worldXZ - _HydroSeabedBounds.xy) * _HydroSeabedBounds.zw;
                if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
                {
                    return;
                }
                float distToEdge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                float blendWeight = smoothstep(0.0, 0.04, distToEdge);
                float bakedY = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, uv, 0).r;
                float fallbackY = _HydroBaseWaterLevel - fallbackDepth;
                float effectiveSeabedY = lerp(fallbackY, bakedY, blendWeight);
                stillWaterDepth = max(0.0, _HydroBaseWaterLevel - effectiveSeabedY);
                hasValidBaked = blendWeight;
                float attenDepth = _HydroSeabedParams.y;
                if (attenDepth > 1e-4)
                {
                    float2 wideOff = float2(5.5, 5.5) * _HydroSeabedBounds.zw;
                    float yL = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, saturate(uv - float2(wideOff.x, 0.0)), 0).r;
                    float yR = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, saturate(uv + float2(wideOff.x, 0.0)), 0).r;
                    float yD = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, saturate(uv - float2(0.0, wideOff.y)), 0).r;
                    float yU = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, saturate(uv + float2(0.0, wideOff.y)), 0).r;
                    float macroSeabedY = lerp(fallbackY, (bakedY + yL + yR + yD + yU) * 0.2, blendWeight);
                    float macroDepth = max(0.0, _HydroBaseWaterLevel - macroSeabedY);
                    float macroAtten = smoothstep(0.0, 1.0, saturate(macroDepth / attenDepth));
                    float beachRunup = smoothstep(0.0, max(1.2, attenDepth * 0.28), stillWaterDepth);
                    shallowAttenuation = macroAtten * lerp(0.18, 1.0, beachRunup);
                    if (stillWaterDepth <= 0.02)
                    {
                        shallowAttenuation *= smoothstep(-1.5, 0.02, _HydroBaseWaterLevel - effectiveSeabedY);
                    }
                }
            }
            float HydroHash21(float2 p)
            {
                p = frac(p * float2(123.34, 456.21));
                p += dot(p, p + 45.32);
                return frac(p.x * p.y);
            }
            float HydroValueNoise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);
                float2 u = f * f * (3.0 - 2.0 * f);
                float a = HydroHash21(i);
                float b = HydroHash21(i + float2(1.0, 0.0));
                float c = HydroHash21(i + float2(0.0, 1.0));
                float d = HydroHash21(i + float2(1.0, 1.0));
                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }
            float3 EvaluateDetailNormalWS(float2 worldXZ, float time, float2 flowXZ, float strength, float distFade)
            {
                if (strength <= 1e-4 || distFade <= 1e-4)
                {
                    return float3(0.0, 1.0, 0.0);
                }
                float tilingA = max(0.005, _DetailNormalParams.x * (_MicroRippleScale / 0.45));
                float tilingB = max(0.005, _DetailNormalParams.y * (_MicroRippleScale / 0.45));
                float speed = _DetailNormalParams.z;
                float3 nTS;
                if (_DetailNormalParams.w > 0.5)
                {
                    if (_HydroFlowMapParams.x > 0.5 || _HydroFlowZoneCount > 0)
                    {
                        float flowCycle = 0.28 * speed;
                        float phase0 = frac(time * flowCycle);
                        float phase1 = frac(time * flowCycle + 0.5);
                        float flowBlend = abs(2.0 * phase0 - 1.0);
                        float2 flowAdvect = flowXZ * 0.35;
                        float2 baseUVA = worldXZ * tilingA;
                        float2 baseUVB = worldXZ * tilingB;
                        float3 nA0 = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, baseUVA - flowAdvect * phase0).rgb * 2.0 - 1.0;
                        float3 nA1 = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, baseUVA - flowAdvect * phase1 + 0.37).rgb * 2.0 - 1.0;
                        float3 rawA = lerp(nA0, nA1, flowBlend);
                        float3 nB0 = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, baseUVB - flowAdvect * 1.45 * phase0).rgb * 2.0 - 1.0;
                        float3 nB1 = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, baseUVB - flowAdvect * 1.45 * phase1 + 0.61).rgb * 2.0 - 1.0;
                        float3 rawB = lerp(nB0, nB1, flowBlend);
                        nTS = normalize(float3(rawA.xy + rawB.xy, max(0.05, rawA.z * rawB.z)));
                    }
                    else
                    {
                        float2 velA = flowXZ * 0.38 + float2(0.32, 0.19);
                        float2 velB = flowXZ * 0.26 + float2(-0.24, 0.37);
                        float2 uvA = worldXZ * tilingA - velA * (time * 0.12 * speed);
                        float2 uvB = worldXZ * tilingB - velB * (time * 0.16 * speed);
                        float3 rawA = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, uvA).rgb * 2.0 - 1.0;
                        float3 rawB = SAMPLE_TEXTURE2D(_DetailNormalMap, sampler_DetailNormalMap, uvB).rgb * 2.0 - 1.0;
                        nTS = normalize(float3(rawA.xy + rawB.xy, max(0.05, rawA.z * rawB.z)));
                    }
                }
                else
                {
                    float eps = 0.08;
                    float2 velA = flowXZ * 0.35 + float2(0.32, 0.19);
                    float2 velB = flowXZ * 0.22 + float2(-0.24, 0.37);
                    float2 pA = worldXZ * _MicroRippleScale - velA * time * 0.45;
                    float2 pB = worldXZ * (_MicroRippleScale * 2.13) - velB * time * 0.62;
                    float h0 = HydroValueNoise(pA) * 0.65 + HydroValueNoise(pB) * 0.35;
                    float hx = HydroValueNoise(pA + float2(eps, 0.0)) * 0.65 + HydroValueNoise(pB + float2(eps * 2.13, 0.0)) * 0.35;
                    float hz = HydroValueNoise(pA + float2(0.0, eps)) * 0.65 + HydroValueNoise(pB + float2(0.0, eps * 2.13)) * 0.35;
                    nTS = normalize(float3(-(hx - h0) / eps * 0.8, -(hz - h0) / eps * 0.8, 1.0));
                }
                float s = strength * distFade;
                return normalize(float3(nTS.x * s, 1.0, nTS.y * s));
            }
            float EvaluateLacyFoam(float2 worldXZ, float time, float2 flowXZ)
            {
                float tiling = max(0.01, _FoamParams.x);
                if (_FoamParams.w > 0.5)
                {
                    if (_HydroFlowMapParams.x > 0.5 || _HydroFlowZoneCount > 0)
                    {
                        float phase0 = frac(time * 0.22);
                        float phase1 = frac(time * 0.22 + 0.5);
                        float flowBlend = abs(2.0 * phase0 - 1.0);
                        float2 adv = flowXZ * 0.42;
                        float f0 = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, worldXZ * tiling - adv * phase0).r;
                        float f1 = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, worldXZ * tiling - adv * phase1 + 0.43).r;
                        float f2 = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, worldXZ * (tiling * 2.0) - adv * 1.4 * phase0).r;
                        return saturate(lerp(f0, f1, flowBlend) * 0.72 + f2 * 0.42);
                    }
                    float2 uv1 = worldXZ * tiling - (flowXZ * 0.28 + float2(0.14, 0.09)) * time * 0.16;
                    float2 uv2 = worldXZ * (tiling * 2.15) - (flowXZ * 0.18 + float2(-0.11, 0.17)) * time * 0.20;
                    float f1 = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, uv1).r;
                    float f2 = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, uv2).r;
                    return saturate(f1 * 0.65 + f2 * 0.5);
                }
                float2 fallbackUV1 = worldXZ * tiling - flowXZ * time * 0.15;
                float2 fallbackUV2 = worldXZ * (tiling * 2.1) - flowXZ * time * 0.2;
                return HydroValueNoise(fallbackUV1 * 2.5) * 0.6 + HydroValueNoise(fallbackUV2 * 2.5) * 0.4;
            }
            void EvaluateMaritimeWakeOptics(
                float2 worldXZ,
                float time,
                float2 flowXZ,
                float2 interNormalXZ,
                float wakeFoam,
                float detailFade,
                out float aeratedMask,
                out float surfaceLace,
                out float2 churnNormalXZ)
            {
                aeratedMask = 0.0;
                surfaceLace = 0.0;
                churnNormalXZ = float2(0.0, 0.0);
                float wakeSlope = length(interNormalXZ);
                if (wakeFoam <= 0.004 && wakeSlope <= 0.42)
                {
                    return;
                }
                float2 eddyDrift = flowXZ * 0.18 + float2(0.09, -0.07);
                float2 warpBase = clamp(interNormalXZ * 0.16, -0.16, 0.16);
                float2 pBase = worldXZ + warpBase;
                float nCoarseA = HydroValueNoise(pBase * 0.82 - eddyDrift * (time * 0.22));
                float nCoarseB = HydroValueNoise(pBase * 0.82 + float2(17.3, 9.1) + eddyDrift * (time * 0.16));
                float2 curlWarp = float2(nCoarseA - 0.5, nCoarseB - 0.5) * 0.46;
                float2 pWarp = pBase + curlWarp;
                float2 rot1 = float2(pWarp.x * 0.60 - pWarp.y * 0.80, pWarp.x * 0.80 + pWarp.y * 0.60);
                float2 rot2 = float2(pWarp.x * -0.74 - pWarp.y * 0.67, pWarp.x * 0.67 - pWarp.y * 0.74);
                float scaleA = max(0.56, _FoamParams.x * 3.50);
                float scaleB = max(1.32, _FoamParams.x * 8.20);
                float webA;
                float webB;
                if (_FoamParams.w > 0.5)
                {
                    webA = SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, pWarp * scaleA - eddyDrift * (time * 0.15)).r;
                    webB = (_HydroQualityParams.x < 1.5)
                        ? SAMPLE_TEXTURE2D(_FoamTex, sampler_FoamTex, rot1 * scaleB + float2(-eddyDrift.y, eddyDrift.x) * (time * 0.21)).r
                        : webA;
                }
                else
                {
                    webA = HydroValueNoise(pWarp * 2.8 - eddyDrift * time * 0.25);
                    webB = HydroValueNoise(rot1 * 6.4 + eddyDrift * time * 0.35);
                }
                float fbmMed   = HydroValueNoise(rot1 * 2.45 + time * float2(0.26, -0.21));
                float2 fineWarp = float2(fbmMed - 0.5, nCoarseB - 0.5) * 0.32;
                float fbmFine  = HydroValueNoise((rot2 + fineWarp) * 5.6 - time * float2(0.38, 0.33));
                float fbmMicro = HydroValueNoise((pWarp - fineWarp * 0.8) * 11.4 + time * float2(-0.46, 0.42));
                float fineFroth = fbmMed * 0.46 + fbmFine * 0.36 + fbmMicro * 0.18;
                float lacyFilaments = saturate(max(webA * 0.96, webB * 0.72));
                float swirlingEnv = lerp(0.58, 1.18, nCoarseA * 0.55 + fbmMed * 0.45);
                float bubbleCloud = saturate(wakeFoam * 1.25) * lerp(0.45, 1.18, nCoarseA * 0.60 + fbmMed * 0.40);
                aeratedMask = smoothstep(0.05, 0.72, bubbleCloud) * 0.84;
                float trailStrength = saturate(wakeFoam * 1.15);
                float webAlpha = smoothstep(lerp(0.62, 0.22, trailStrength), lerp(0.92, 0.66, trailStrength), lacyFilaments * swirlingEnv);
                webAlpha *= smoothstep(0.04, 0.30, wakeFoam) * 0.80;
                float boilCore = smoothstep(0.26, 0.88, wakeFoam);
                float frothyVeil = smoothstep(lerp(0.68, 0.38, boilCore), lerp(0.92, 0.74, boilCore), fineFroth * 0.72 + webB * 0.45) * boilCore * 0.72;
                float kelvinCrest = smoothstep(0.52, 0.88, wakeSlope) * smoothstep(0.36, 0.76, lacyFilaments * 0.7 + fineFroth * 0.4) * 0.45;
                surfaceLace = saturate(max(max(webAlpha, frothyVeil), kelvinCrest));
                float churnEnv = smoothstep(0.06, 0.65, wakeFoam) * detailFade * 0.34;
                churnNormalXZ = float2((fbmFine - 0.5) * 0.70 + (fbmMicro - 0.5) * 0.35, (webB - 0.35) * 0.60 + (fbmFine - 0.5) * 0.40) * churnEnv;
            }
            float EvaluateGGXSpecular(float3 N, float3 V, float3 L, float roughness)
            {
                float3 H = normalize(L + V);
                float NdotH = saturate(dot(N, H));
                float NdotL = saturate(dot(N, L));
                float NdotV = max(0.001, saturate(dot(N, V)));
                float a = max(0.004, roughness * roughness);
                float a2 = a * a;
                float denom = (NdotH * NdotH) * (a2 - 1.0) + 1.0;
                float D = a2 / max(1e-5, PI * denom * denom);
                float k = (roughness + 1.0);
                k = (k * k) * 0.125;
                float Gv = NdotV / (NdotV * (1.0 - k) + k);
                float Gl = NdotL / (NdotL * (1.0 - k) + k);
                return (D * Gv * Gl) / max(0.001, 4.0 * NdotV * NdotL + 0.001) * NdotL;
            }
            float3 EvaluateRainRingLayer(float2 worldXZ, float time, float scale, float speed, float seedOffset)
            {
                float2 p = worldXZ * scale;
                float2 cell = floor(p);
                float2 f = frac(p);
                float h1 = HydroHash21(cell + seedOffset);
                float h2 = HydroHash21(cell * 1.37 + seedOffset + 19.19);
                float h3 = HydroHash21(cell * 2.11 + seedOffset + 73.7);
                float2 center = float2(0.20 + 0.60 * h1, 0.20 + 0.60 * h2);
                float t = frac(time * speed + h3);
                float2 diff = f - center;
                float dist = length(diff);
                float radius = t * 0.48;
                float band = dist - radius;
                float envelope = exp(-abs(band) * 9.5) * (1.0 - t) * smoothstep(0.0, 0.05, t) * smoothstep(0.49, 0.24, dist);
                float slope = cos(band * 48.0) * envelope;
                float2 normalXZ = (diff / max(dist, 0.008)) * slope;
                float impactLife = smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.04, 0.15, t));
                float crown = exp(-dist * 24.0) * impactLife;
                return float3(normalXZ.x, normalXZ.y, crown);
            }
            float EvaluateLocalRainIntensity(float2 worldXZ)
            {
                if (_HydroRainZoneCount <= 0)
                {
                    return 0.0;
                }
                float maxRain = 0.0;
                int count = min(_HydroRainZoneCount, 8);
                [loop]
                for (int i = 0; i < count; i++)
                {
                    float4 ps = _HydroRainZonePosSize[i];
                    float4 rp = _HydroRainZoneRotParams[i];
                    float inten = rp.z;
                    if (inten <= 0.001) continue;
                    float2 d = worldXZ - ps.xy;
                    if (rp.w >= 0.0)
                    {
                        float outerR = max(0.5, ps.z);
                        float feather = clamp(ps.w, 0.25, outerR);
                        float distSq = dot(d, d);
                        if (distSq < outerR * outerR)
                        {
                            float dist = sqrt(distSq);
                            float w = smoothstep(outerR, outerR - feather, dist);
                            maxRain = max(maxRain, inten * w);
                        }
                    }
                    else
                    {
                        float2 localXZ = abs(float2(d.x * rp.x - d.y * rp.y, d.x * rp.y + d.y * rp.x));
                        float2 halfExt = max(float2(0.5, 0.5), ps.zw);
                        if (localXZ.x < halfExt.x && localXZ.y < halfExt.y)
                        {
                            float feather = max(0.25, -rp.w);
                            float wx = smoothstep(halfExt.x, halfExt.x - feather, localXZ.x);
                            float wz = smoothstep(halfExt.y, halfExt.y - feather, localXZ.y);
                            maxRain = max(maxRain, inten * wx * wz);
                        }
                    }
                }
                return maxRain;
            }
            void EvaluateRainRipples(float2 worldXZ, float time, float rainIntensity, float camDist, out float2 rainNormalXZ, out float rainSplashFoam)
            {
                rainNormalXZ = float2(0.0, 0.0);
                rainSplashFoam = 0.0;
                if (rainIntensity <= 0.005 || camDist > 125.0)
                {
                    return;
                }
                float distFade = saturate(1.0 - camDist / 110.0);
                float nearDetail = saturate(1.0 - camDist / 52.0);
                float heavyBoost = smoothstep(0.30, 0.95, rainIntensity);
                float3 r0 = EvaluateRainRingLayer(worldXZ, time, 0.95, 1.65, 1.7);
                float3 r1 = EvaluateRainRingLayer(worldXZ + float2(3.71, 5.13), time, 1.55, 2.05, 17.3);
                float3 r2 = EvaluateRainRingLayer(worldXZ + float2(8.29, 2.41), time, 2.35, 2.55, 41.9);
                float2 nSum = r0.xy * 0.68 + r1.xy * 0.60 + r2.xy * 0.52;
                float crownSum = r0.z * 0.85 + r1.z * 0.80 + r2.z * 0.72;
                if (_HydroQualityParams.x < 0.5 && heavyBoost > 0.02)
                {
                    float3 r3 = EvaluateRainRingLayer(worldXZ + float2(13.17, 7.63), time, 3.45, 3.15, 79.1);
                    float3 r4 = EvaluateRainRingLayer(worldXZ + float2(21.43, 15.89), time, 4.85, 3.80, 127.4);
                    nSum += (r3.xy * 0.46 + r4.xy * 0.36) * heavyBoost;
                    crownSum += (r3.z * 0.65 + r4.z * 0.55) * heavyBoost;
                }
                float strength = pow(saturate(rainIntensity), 0.85) * lerp(0.90, 1.52, heavyBoost);
                rainNormalXZ = nSum * (strength * distFade);
                float splashPops = saturate(crownSum * 1.15) * smoothstep(0.28, 0.90, rainIntensity) * nearDetail * 0.62;
                rainSplashFoam = splashPops;
            }
            void EvaluateRadialDisturbanceShear(float2 worldXZ, float time, float camDist, out float2 shearNormalXZ, out float shearFoam)
            {
                shearNormalXZ = float2(0.0, 0.0);
                shearFoam = 0.0;
                if (_HydroFlowZoneCount <= 0 || camDist > 160.0)
                {
                    return;
                }
                float distFade = saturate(1.0 - camDist / 145.0);
                int count = min(_HydroFlowZoneCount, 32);
                [loop]
                for (int i = 0; i < count; i++)
                {
                    float4 dt = _HydroFlowZoneDirType[i];
                    float4 sp = _HydroFlowZoneStrength[i];
                    if (sp.w < 0.5 || dt.z < 1.5 || dt.z > 2.5 || sp.x <= 0.6) continue;
                    float4 ps = _HydroFlowZonePosSize[i];
                    float outerR = max(1.0, ps.z);
                    float2 d = worldXZ - ps.xy;
                    float distSq = dot(d, d);
                    if (distSq >= outerR * outerR || distSq < 1e-5) continue;
                    float dist = sqrt(distSq);
                    float rNorm = dist / outerR;
                    float2 rad = d / dist;
                    float2 tang = float2(-rad.y, rad.x);
                    float speedNorm = saturate((sp.x - 0.6) / 4.2);
                    float coreMask = smoothstep(0.0, 0.14, rNorm);
                    float outerMask = smoothstep(1.0, 0.22, rNorm);
                    float env = coreMask * outerMask * speedNorm * distFade;
                    if (env <= 0.005) continue;
                    float2 advA = worldXZ * 0.58 - rad * (time * 3.4);
                    float2 advB = worldXZ * 1.45 - rad * (time * 5.6);
                    float nA = HydroValueNoise(advA);
                    float nB = HydroValueNoise(advB);
                    float turb = nA * 0.65 + nB * 0.35;
                    float phase1 = dist * 3.2 - time * 9.2 + turb * 5.4;
                    float phase2 = dist * 6.4 - time * 14.8 + nB * 4.6;
                    float radialSlope = (cos(phase1) * 0.62 + cos(phase2) * 0.38) * env * 0.82;
                    float crossSlope = (nB - 0.5) * env * 0.42;
                    shearNormalXZ += (rad * radialSlope + tang * crossSlope);
                    float jetBand = smoothstep(0.08, 0.28, rNorm) * smoothstep(0.88, 0.34, rNorm);
                    float streakNoise = HydroValueNoise(float2(atan2(rad.y, rad.x) * 7.5 + nA * 2.2, dist * 0.72 - time * 2.4));
                    float crestBreak = smoothstep(0.46, 0.86, streakNoise * 0.65 + nB * 0.45);
                    float foamScale = sp.y > 0.005 ? clamp(sp.y, 0.0, 1.8) : 0.75;
                    shearFoam = max(shearFoam, jetBand * speedNorm * crestBreak * 0.62 * foamScale * distFade);
                }
            }
            float2 EvaluateFlowZonesXZ(float2 worldXZ)
            {
                float2 sum = float2(0.0, 0.0);
                float2 pathDirSum = float2(0.0, 0.0);
                float pathSpeedSum = 0.0;
                float pathWeightSum = 0.0;
                float pathMaxWeight = 0.0;
                int count = min(_HydroFlowZoneCount, 32);
                [loop]
                for (int i = 0; i < count; i++)
                {
                    float4 ps = _HydroFlowZonePosSize[i];
                    float4 dt = _HydroFlowZoneDirType[i];
                    float4 sp = _HydroFlowZoneStrength[i];
                    if (sp.w < 0.5) continue;
                    float2 d = worldXZ - ps.xy;
                    float falloffPow = max(0.5, dt.w);
                    if (dt.z > 2.5)
                    {
                        float2 dir = dt.xy;
                        float halfW = max(0.5, ps.z);
                        float halfL = max(0.1, ps.w);
                        float proj = clamp(dot(d, dir), -halfL, halfL);
                        float2 closest = dir * proj;
                        float2 delta = d - closest;
                        float distSq = dot(delta, delta);
                        if (distSq < halfW * halfW)
                        {
                            float nx = sqrt(distSq) / halfW;
                            float w = pow(max(1e-5, smoothstep(1.0, 0.0, nx)), falloffPow * 0.75);
                            pathDirSum += dir * w;
                            pathSpeedSum += sp.x * w;
                            pathWeightSum += w;
                            pathMaxWeight = max(pathMaxWeight, w);
                        }
                    }
                    else if (dt.z > 0.5 && dt.z < 1.5)
                    {
                        float2 dir = dt.xy;
                        float2 right = float2(dir.y, -dir.x);
                        float localZ = dot(d, dir);
                        float localX = dot(d, right);
                        float nx = abs(localX) / max(0.5, ps.z);
                        float nz = abs(localZ) / max(0.5, ps.w);
                        if (nx < 1.0 && nz < 1.0)
                        {
                            float wx = smoothstep(1.0, 0.0, nx);
                            float wz = smoothstep(1.0, 0.0, nz);
                            float w = pow(max(1e-5, wx * wz), falloffPow * 0.65);
                            sum += dir * (sp.x * w);
                        }
                    }
                    else
                    {
                        float outerR = max(0.5, ps.z);
                        float distSq = dot(d, d);
                        if (distSq < outerR * outerR && distSq > 1e-6)
                        {
                            float dist = sqrt(distSq);
                            float2 rad = d / dist;
                            float outerAtten = pow(max(1e-5, smoothstep(1.0, 0.0, dist / outerR)), falloffPow);
                            if (dt.z < 0.5)
                            {
                                float coreRamp = smoothstep(0.0, max(0.3, sp.z), dist);
                                float2 tanDir = float2(-rad.y, rad.x);
                                sum += (tanDir * sp.x - rad * sp.y) * (coreRamp * outerAtten);
                            }
                            else
                            {
                                float radialCoreRamp = smoothstep(0.0, max(0.8, outerR * 0.22), dist);
                                sum += rad * (sp.x * radialCoreRamp * outerAtten);
                            }
                        }
                    }
                }
                if (pathWeightSum > 1e-4)
                {
                    float dirLen = length(pathDirSum);
                    if (dirLen > 1e-5)
                    {
                        float avgSpeed = pathSpeedSum / pathWeightSum;
                        sum += (pathDirSum / dirLen) * (avgSpeed * pathMaxWeight);
                    }
                }
                return sum;
            }
            float2 SampleEffectiveFlowXZ(float2 worldXZ)
            {
                float2 baseFlow = _HydroFlowVelocity.xz;
                if (_HydroFlowMapParams.x > 0.5)
                {
                    float2 uv = (worldXZ - _HydroFlowMapBounds.xy) * _HydroFlowMapBounds.zw;
                    if (uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0)
                    {
                        float edgeDist = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                        float edgeFade = smoothstep(0.0, 0.14, edgeDist);
                        float2 rg = SAMPLE_TEXTURE2D(_HydroFlowMapTex, sampler_HydroFlowMapTex, uv).rg;
                        float2 mapVel = (rg * 2.0 - 1.0) * _HydroFlowMapParams.y;
                        baseFlow = lerp(baseFlow, mapVel + _HydroFlowVelocity.xz, edgeFade);
                    }
                }
                if (_HydroFlowZoneCount > 0)
                {
                    baseFlow += EvaluateFlowZonesXZ(worldXZ);
                }
                return baseFlow;
            }
            float SampleInteractionVertexDisp(float2 worldXZ)
            {
                if (_HydroInteractionParams.x < 0.5)
                {
                    return 0.0;
                }
                float2 uv = (worldXZ - _HydroInteractionBounds.xy) * _HydroInteractionBounds.zw;
                if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
                {
                    return 0.0;
                }
                float edge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                float fade = smoothstep(0.0, 0.08, edge);
                float h = SAMPLE_TEXTURE2D_LOD(_HydroInteractionTex, sampler_HydroInteractionTex, uv, 0).r;
                return h * _HydroInteractionParams.y * fade;
            }
            void SampleInteractionFragment(float2 worldXZ, out float3 rippleNormalOffset, out float wakeFoam)
            {
                rippleNormalOffset = float3(0.0, 0.0, 0.0);
                wakeFoam = 0.0;
                if (_HydroInteractionParams.x < 0.5)
                {
                    return;
                }
                float2 uv = (worldXZ - _HydroInteractionBounds.xy) * _HydroInteractionBounds.zw;
                if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
                {
                    return;
                }
                float edge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                float fade = smoothstep(0.0, 0.14, edge);
                float foamFade = smoothstep(0.0, 0.24, edge);
                float2 texel = _HydroInteractionTex_TexelSize.xy;
                if (texel.x <= 1e-6)
                {
                    texel = float2(1.0 / 512.0, 1.0 / 512.0);
                }
                float4 center = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv);
                float str = _HydroInteractionParams.z * 2.35 * fade;
                float2 rawGrad;
                if (_HydroQualityParams.x < 0.5)
                {
                    float hL = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv - float2(texel.x, 0.0)).r;
                    float hR = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv + float2(texel.x, 0.0)).r;
                    float hD = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv - float2(0.0, texel.y)).r;
                    float hU = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv + float2(0.0, texel.y)).r;
                    rawGrad = float2(hL - hR, hD - hU) * str;
                }
                else
                {
                    float hR = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv + float2(texel.x, 0.0)).r;
                    float hU = SAMPLE_TEXTURE2D(_HydroInteractionTex, sampler_HydroInteractionTex, uv + float2(0.0, texel.y)).r;
                    rawGrad = float2(center.r - hR, center.r - hU) * (str * 2.0);
                }
                float rawLen = length(rawGrad);
                float compLen = rawLen / (1.0 + rawLen * 1.18);
                float2 safeGrad = rawLen > 1e-5 ? (rawGrad / rawLen) * compLen : float2(0.0, 0.0);
                rippleNormalOffset = float3(safeGrad.x, 0.0, safeGrad.y);
                wakeFoam = saturate(center.b * _HydroInteractionParams.w * foamFade);
            }
            Varyings Vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                float3 worldBase = TransformObjectToWorld(input.positionOS.xyz);
                worldBase.xz += _HydroClipmapOriginXZ.xy;
                float stillWaterDepth, shallowAtten, hasValidBaked;
                SampleBakedSeabed(worldBase.xz, stillWaterDepth, shallowAtten, hasValidBaked);
                HydroWaveDisplacement wave = EvaluateHydroGerstnerWaves(worldBase.xz, _HydroWaterTime, shallowAtten, input.uv.y);
                float interDispY = SampleInteractionVertexDisp(worldBase.xz);
                float3 posWS = worldBase + wave.offset;
                posWS.y += interDispY;
                output.positionWS = posWS;
                output.normalWS = wave.normal;
                output.waveInfo = float3(
                    wave.steepness,
                    _HydroSeabedParams.x > 0.5 ? max(0.0, stillWaterDepth + wave.offset.y + interDispY) : -1.0,
                    shallowAtten);
                output.positionCS = TransformWorldToHClip(posWS);
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.undisturbedXZFog = float3(worldBase.x, worldBase.z, ComputeFogFactor(output.positionCS.z));
                return output;
            }
            half4 Frag(Varyings input, FRONT_FACE_TYPE facing : FRONT_FACE_SEMANTIC) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                bool isFrontFace = IS_FRONT_VFACE(facing, true, false);
                float2 screenUV = input.screenPos.xy / max(input.screenPos.w, 1e-5);
                float3 V = GetWorldSpaceNormalizeViewDir(input.positionWS);
                float camDist = length(_WorldSpaceCameraPos - input.positionWS);
                float detailFade = saturate(1.0 - camDist / 320.0);
                float2 effectiveFlowXZ = SampleEffectiveFlowXZ(input.positionWS.xz);
                int maxFragWaves = (int)(_HydroQualityParams.y + 0.5);
                float3 macroN = normalize(input.normalWS);
                float effectiveSteepness = input.waveInfo.x;
                if (maxFragWaves > 0 && camDist < 640.0)
                {
                    float pixelSteepness;
                    float3 analyticN = EvaluateHydroGerstnerNormalAndSteepness(
                        input.undisturbedXZFog.xy,
                        _HydroWaterTime,
                        input.waveInfo.z,
                        pixelSteepness,
                        maxFragWaves);
                    float horizonBlend = saturate((camDist - 380.0) / 260.0);
                    macroN = normalize(lerp(analyticN, macroN, horizonBlend));
                    effectiveSteepness = lerp(max(pixelSteepness, effectiveSteepness * 0.5), effectiveSteepness, horizonBlend);
                }
                float3 detailN = EvaluateDetailNormalWS(
                    input.positionWS.xz,
                    _HydroWaterTime,
                    effectiveFlowXZ,
                    _MicroRippleStrength,
                    detailFade);
                float effectiveRain = max(_HydroQualityParams.w, EvaluateLocalRainIntensity(input.positionWS.xz));
                float2 rainOffset;
                float rainSplashFoam;
                EvaluateRainRipples(input.positionWS.xz, _HydroWaterTime, effectiveRain, camDist, rainOffset, rainSplashFoam);
                float2 radialShearOffset;
                float radialShearFoam;
                EvaluateRadialDisturbanceShear(input.positionWS.xz, _HydroWaterTime, camDist, radialShearOffset, radialShearFoam);
                float3 interNormalOffset;
                float wakeFoam;
                SampleInteractionFragment(input.positionWS.xz, interNormalOffset, wakeFoam);
                float wakeAeratedMask;
                float interactiveWakeFoam;
                float2 wakeChurnOffset;
                EvaluateMaritimeWakeOptics(
                    input.positionWS.xz,
                    _HydroWaterTime,
                    effectiveFlowXZ,
                    interNormalOffset.xz,
                    wakeFoam,
                    detailFade,
                    wakeAeratedMask,
                    interactiveWakeFoam,
                    wakeChurnOffset);
                float3 N = normalize(float3(
                    macroN.x + detailN.x + rainOffset.x + radialShearOffset.x + interNormalOffset.x + wakeChurnOffset.x,
                    macroN.y * detailN.y,
                    macroN.z + detailN.z + rainOffset.y + radialShearOffset.y + interNormalOffset.z + wakeChurnOffset.y));
                float4 shadowCoord = TransformWorldToShadowCoord(input.positionWS);
                Light mainLight = GetMainLight(shadowCoord);
                float3 L = mainLight.direction;
                float3 lightColor = mainLight.color * mainLight.shadowAttenuation;
                if (!isFrontFace)
                {
                    float3 underN = -N;
                    float underNdotV = saturate(dot(underN, V));
                    float snellWindow = smoothstep(0.28, 0.66, underNdotV);
                    float2 underRefrOffset = underN.xz * (_RefractionStrength * 1.25) * detailFade;
                    float2 underRefrUV = saturate(screenUV + underRefrOffset);
                    float surfEyeDepth = LinearEyeDepth(input.positionCS.z, _ZBufferParams);
                    float refrEyeDepth = LinearEyeDepth(SampleSceneDepth(underRefrUV), _ZBufferParams);
                    float2 safeUnderUV = (refrEyeDepth >= surfEyeDepth - 0.05) ? underRefrUV : screenUV;
                    float3 aboveSceneCol = SampleSceneColor(safeUnderUV);
                    float sunThrough = pow(saturate(dot(normalize(-V + underN * 0.22), L)), 64.0);
                    float3 windowColor = aboveSceneCol + mainLight.color * sunThrough * 1.45;
                    float3 tirReflDir = reflect(-V, underN);
                    float tirRippleLight = saturate(dot(underN, L)) * 0.35 + pow(saturate(dot(tirReflDir, L)), 18.0) * 0.25;
                    float3 tirColor = lerp(_UnderwaterFogColor.rgb * 0.55, _ShallowColor.rgb * 0.75, saturate(tirRippleLight));
                    float3 finalUnder = lerp(tirColor, windowColor, snellWindow);
                    return half4(finalUnder, 1.0h);
                }
                float rawSceneDepth = SampleSceneDepth(screenUV);
                float sceneEyeDepth = LinearEyeDepth(rawSceneDepth, _ZBufferParams);
                float surfaceEyeDepth = LinearEyeDepth(input.positionCS.z, _ZBufferParams);
                float rawWaterThickness = max(0.0, sceneEyeDepth - surfaceEyeDepth);
                float bakedDepth = input.waveInfo.y;
                float opticalDepth = rawWaterThickness;
                float3 refractedScene = float3(0.0, 0.0, 0.0);
                bool useRefraction = _HydroQualityParams.z > 0.5;
                if (useRefraction)
                {
                    float2 refrOffset = N.xz * _RefractionStrength * saturate(rawWaterThickness * 0.35) * detailFade;
                    float2 refrUV = saturate(screenUV + refrOffset);
                    if (_HydroQualityParams.x < 0.5)
                    {
                        float refrSceneDepth = LinearEyeDepth(SampleSceneDepth(refrUV), _ZBufferParams);
                        float refrThickness = refrSceneDepth - surfaceEyeDepth;
                        bool validRefraction = refrThickness > 0.0;
                        float2 finalRefrUV = validRefraction ? refrUV : screenUV;
                        opticalDepth = validRefraction ? refrThickness : rawWaterThickness;
                        refractedScene = SampleSceneColor(finalRefrUV);
                    }
                    else
                    {
                        refractedScene = SampleSceneColor(lerp(screenUV, refrUV, 0.65));
                    }
                }
                float effectiveShoreDepth = bakedDepth >= 0.0 ? min(opticalDepth, bakedDepth) : opticalDepth;
                float3 fresnelN = normalize(float3(
                    macroN.x + detailN.x + rainOffset.x * 0.22 + radialShearOffset.x * 0.45 + interNormalOffset.x * 0.42 + wakeChurnOffset.x * 0.35,
                    macroN.y * detailN.y,
                    macroN.z + detailN.z + rainOffset.y * 0.22 + radialShearOffset.y * 0.45 + interNormalOffset.z * 0.42 + wakeChurnOffset.y * 0.35));
                float NdotV = saturate(dot(fresnelN, V));
                float fresnel = saturate(0.02 + 0.98 * pow(1.0 - NdotV, _FresnelPower));
                float perceptualRoughness = saturate(1.0 - _Smoothness);
                float specRoughness = max(0.035, perceptualRoughness);
                float3 addDiffuse = float3(0.0, 0.0, 0.0);
                float3 addSpecular = float3(0.0, 0.0, 0.0);
                #if defined(_ADDITIONAL_LIGHTS)
                {
                    InputData inputData = (InputData)0;
                    inputData.positionWS = input.positionWS;
                    inputData.normalizedScreenSpaceUV = screenUV;
                    uint pixelLightCount = GetAdditionalLightsCount();
                    #if USE_FORWARD_PLUS
                    for (uint lightIndex = 0; lightIndex < min(URP_FP_DIRECTIONAL_LIGHTS_COUNT, MAX_VISIBLE_LIGHTS); lightIndex++)
                    {
                        Light addLight = GetAdditionalLight(lightIndex, input.positionWS, half4(1, 1, 1, 1));
                        float3 addCol = addLight.color * (addLight.distanceAttenuation * addLight.shadowAttenuation);
                        float addNdotL = saturate(dot(N, addLight.direction));
                        addDiffuse += addCol * (addNdotL * 0.72 + 0.18);
                        addSpecular += addCol * EvaluateGGXSpecular(N, V, addLight.direction, specRoughness) * (0.45 + 0.55 * fresnel);
                    }
                    #endif
                    LIGHT_LOOP_BEGIN(pixelLightCount)
                        Light addLight = GetAdditionalLight(lightIndex, input.positionWS, half4(1, 1, 1, 1));
                        float3 addCol = addLight.color * (addLight.distanceAttenuation * addLight.shadowAttenuation);
                        float addNdotL = saturate(dot(N, addLight.direction));
                        addDiffuse += addCol * (addNdotL * 0.72 + 0.18);
                        addSpecular += addCol * EvaluateGGXSpecular(N, V, addLight.direction, specRoughness) * (0.45 + 0.55 * fresnel);
                    LIGHT_LOOP_END
                }
                #endif
                float visMeters = _AbsorptionCoefficients.w > 0.1 ? _AbsorptionCoefficients.w : 16.0;
                float visExtinction = exp(-opticalDepth * (2.4 / max(0.8, visMeters)));
                float3 transmittance = exp(-opticalDepth * max(0.001, _AbsorptionCoefficients.xyz)) * lerp(0.35, 1.0, visExtinction);
                float deepBlend = 1.0 - exp(-opticalDepth / max(0.4, _OpticalDepthScale));
                float NdotL = saturate(dot(N, L));
                float3 ambientGI = SampleSH(N);
                float3 totalDiffuseLight = lightColor * (NdotL * 0.65 + 0.35) + addDiffuse + ambientGI * 0.55;
                float3 waterScatter = lerp(_ShallowColor.rgb, _DeepColor.rgb, deepBlend) * totalDiffuseLight;
                float3 underwaterColor = useRefraction
                    ? (refractedScene * transmittance + waterScatter * (1.0 - transmittance))
                    : waterScatter;
                float3 sssDir = normalize(L + N * 0.35);
                float sssView = pow(saturate(dot(V, -sssDir)), 4.0);
                float waveHeightLift = saturate((input.positionWS.y - _HydroBaseWaterLevel) * 0.55 + 0.2);
                float sssMask = saturate(waveHeightLift * 0.65 + effectiveSteepness * 0.85);
                float3 sss = _SubsurfaceColor.rgb * mainLight.color * (sssView * 0.8 + 0.2 * NdotL) * sssMask * _SubsurfaceIntensity;
                underwaterColor += sss;
                if (wakeAeratedMask > 0.002)
                {
                    float3 aeratedBase = lerp(
                        _ShallowColor.rgb * 1.45 + float3(0.05, 0.24, 0.26),
                        lerp(_SubsurfaceColor.rgb, float3(0.42, 0.80, 0.84), 0.52),
                        saturate(wakeFoam * 0.85));
                    float3 aeratedLit = aeratedBase * (lightColor * (NdotL * 0.64 + 0.36) + addDiffuse + ambientGI * 0.66);
                    underwaterColor = lerp(underwaterColor, aeratedLit, wakeAeratedMask);
                }
                float3 reflectDir = reflect(-V, N);
                reflectDir.y = max(reflectDir.y, 0.02);
                half3 envReflection = GlossyEnvironmentReflection(reflectDir, input.positionWS, perceptualRoughness, 1.0h, screenUV);
                half3 finalReflection = envReflection;
                if (_HydroPlanarReflectionParams.x > 0.5)
                {
                    float2 planarDistort = N.xz * _HydroPlanarReflectionParams.z * (0.4 + 0.6 * detailFade);
                    float2 planarUV = saturate(screenUV + planarDistort);
                    half3 planarCol = SAMPLE_TEXTURE2D(_HydroPlanarReflectionTex, sampler_HydroPlanarReflectionTex, planarUV).rgb;
                    finalReflection = lerp(envReflection, planarCol, saturate(_HydroPlanarReflectionParams.y));
                }
                float ggx = EvaluateGGXSpecular(N, V, L, specRoughness);
                float3 sunSpecular = lightColor * ggx * (0.35 + 0.65 * fresnel);
                float3 surfaceColor = lerp(underwaterColor, finalReflection, fresnel) + sunSpecular + addSpecular;
                float lacyFoam = EvaluateLacyFoam(input.positionWS.xz, _HydroWaterTime, effectiveFlowXZ);
                float shoreDist = max(0.05, _ShoreFoamDistance);
                float shoreFactor = 1.0 - smoothstep(0.0, shoreDist, effectiveShoreDepth);
                float surfPulse = 0.5 + 0.5 * sin(effectiveShoreDepth * _FoamParams.y - _HydroWaterTime * _FoamParams.z + lacyFoam * 3.2);
                float lacyCutoff = smoothstep(0.36, 0.82, lacyFoam + shoreFactor * 0.24);
                float surfBands = shoreFactor * smoothstep(0.40, 0.94, surfPulse) * lacyCutoff * 0.72;
                float contactLine = (1.0 - smoothstep(0.0, 0.16, effectiveShoreDepth)) * smoothstep(0.24, 0.78, lacyFoam + 0.18) * 0.70;
                float shoreFoam = saturate(max(surfBands, contactLine));
                float crestFoam = smoothstep(_CrestFoamThreshold, 1.0, effectiveSteepness) * _CrestFoamIntensity * smoothstep(0.22, 0.75, lacyFoam);
                float flowSpeed = length(effectiveFlowXZ);
                float rapidStreaks = (_HydroFlowMapParams.x > 0.5 || _HydroFlowZoneCount > 0)
                    ? smoothstep(3.8, 8.5, flowSpeed) * smoothstep(0.54, 0.90, lacyFoam) * 0.24
                    : 0.0;
                float disturbanceFoam = saturate(radialShearFoam * smoothstep(0.16, 0.72, lacyFoam + 0.28));
                float totalFoam = saturate(max(max(max(shoreFoam, crestFoam), max(interactiveWakeFoam, rapidStreaks)), max(disturbanceFoam, rainSplashFoam)));
                float3 foamEdgeTint = lerp(lerp(_ShallowColor.rgb, _FoamColor.rgb, 0.62), _FoamColor.rgb, smoothstep(0.12, 0.62, totalFoam));
                float3 foamShadowTint = lerp(float3(0.68, 0.84, 0.92), float3(1.0, 1.0, 1.0), saturate(NdotL * 0.82 + 0.24));
                float3 litFoam = foamEdgeTint * foamShadowTint * (lightColor * (NdotL * 0.76 + 0.24) + addDiffuse + ambientGI * 0.62)
                               + (sunSpecular + addSpecular) * 0.22;
                surfaceColor = lerp(surfaceColor, litFoam, totalFoam);
                float baseAlpha = useRefraction
                    ? saturate(effectiveShoreDepth * 4.2 + totalFoam * 0.42)
                    : saturate(max(1.0 - exp(-opticalDepth * 0.85), fresnel * 0.65) + totalFoam * 0.55) * saturate(effectiveShoreDepth * 4.2 + totalFoam * 0.42);
                surfaceColor = MixFog(surfaceColor, input.undisturbedXZFog.z);
                return half4(surfaceColor, baseAlpha);
            }
            ENDHLSL
        }
    }
    FallBack Off
}
