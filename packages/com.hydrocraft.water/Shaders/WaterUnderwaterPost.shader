Shader "HydroCraft/URP/WaterUnderwaterPost"
{
    Properties
    {
        _UnderwaterFogColor ("Underwater Fog Color", Color) = (0.02, 0.16, 0.26, 1.0)
        _UnderwaterShallowColor ("Underwater Shallow Tint", Color) = (0.06, 0.42, 0.48, 1.0)
        _UnderwaterAbsorption ("Underwater Absorption RGB", Vector) = (0.42, 0.14, 0.06, 0.0)
        _UnderwaterFogDensity ("Underwater Fog Density", Float) = 0.045
        _UnderwaterCausticsIntensity ("Underwater Caustics Intensity", Float) = 0.65
        _UnderwaterDistortion ("Underwater Lens Distortion", Float) = 0.004
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
        }
        Pass
        {
            Name "HydroCraftUnderwaterPostPass"
            ZTest Always
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
            #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"
            #include "WaterGerstner.hlsl"
            float4 _HydroNearBL[2];
            float4 _HydroNearBR[2];
            float4 _HydroNearTL[2];
            float4 _HydroNearTR[2];
            float4 _HydroEyePos[2];
            float4 _HydroEyeFwd[2];
            float _HydroBaseWaterLevel;
            float4 _HydroFlowVelocity;
            TEXTURE2D(_HydroSeabedHeightTex);
            SAMPLER(sampler_HydroSeabedHeightTex);
            float4 _HydroSeabedBounds;
            float4 _HydroSeabedParams;
            float4 _UnderwaterFogColor;
            float4 _UnderwaterShallowColor;
            float4 _UnderwaterAbsorption;
            float _UnderwaterFogDensity;
            float _UnderwaterVisibilityMeters;
            float _UnderwaterCausticsIntensity;
            float _UnderwaterDistortion;
            float HydroCausticPattern(float2 p, float time)
            {
                float2 i = floor(p);
                float2 f = frac(p);
                float minDist1 = 4.0;
                float minDist2 = 4.0;
                [unroll]
                for (int y = -1; y <= 1; y++)
                {
                    [unroll]
                    for (int x = -1; x <= 1; x++)
                    {
                        float2 neighbor = float2(x, y);
                        float2 cell = i + neighbor;
                        float2 h = frac(sin(float2(dot(cell, float2(127.1, 311.7)), dot(cell, float2(269.5, 183.3)))) * 43758.5453);
                        float2 pt = 0.5 + 0.42 * sin(time * 1.15 + 6.2831853 * h);
                        float2 diff = neighbor + pt - f;
                        float d = dot(diff, diff);
                        if (d < minDist1)
                        {
                            minDist2 = minDist1;
                            minDist1 = d;
                        }
                        else if (d < minDist2)
                        {
                            minDist2 = d;
                        }
                    }
                }
                float edge = sqrt(minDist2) - sqrt(minDist1);
                return pow(saturate(1.0 - smoothstep(0.0, 0.24, edge)), 2.2);
            }
            float3 EvaluateChromaticCaustics(float2 worldXZ, float time, float2 flowXZ)
            {
                float2 advectA = worldXZ * 0.48 - (flowXZ * 0.22 + float2(0.18, 0.11)) * time * 0.55;
                float2 advectB = worldXZ * 0.78 - (flowXZ * 0.14 + float2(-0.15, 0.21)) * time * 0.65;
                float2 disp = float2(0.025, 0.018);
                float r = HydroCausticPattern(advectA + disp, time) * 0.65 + HydroCausticPattern(advectB + disp, time * 1.1) * 0.45;
                float g = HydroCausticPattern(advectA, time) * 0.65 + HydroCausticPattern(advectB, time * 1.1) * 0.45;
                float b = HydroCausticPattern(advectA - disp, time) * 0.65 + HydroCausticPattern(advectB - disp, time * 1.1) * 0.45;
                return float3(r, g, b);
            }
            float SampleUnderwaterShallowAtten(float2 worldXZ)
            {
                if (_HydroSeabedParams.x < 0.5 || _HydroSeabedParams.y <= 1e-4)
                {
                    return 1.0;
                }
                float2 uv = (worldXZ - _HydroSeabedBounds.xy) * _HydroSeabedBounds.zw;
                if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
                {
                    return 1.0;
                }
                float distToEdge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                float blendWeight = smoothstep(0.0, 0.04, distToEdge);
                float bakedY = SAMPLE_TEXTURE2D_LOD(_HydroSeabedHeightTex, sampler_HydroSeabedHeightTex, uv, 0).r;
                float fallbackY = _HydroBaseWaterLevel - max(0.1, _HydroSeabedParams.z);
                float effectiveSeabedY = lerp(fallbackY, bakedY, blendWeight);
                float stillWaterDepth = max(0.0, _HydroBaseWaterLevel - effectiveSeabedY);
                return smoothstep(0.0, 1.0, saturate(stillWaterDepth / _HydroSeabedParams.y));
            }
            float EvaluateLensWaveHeightExact(float2 targetXZ, float time)
            {
                float atten = SampleUnderwaterShallowAtten(targetXZ);
                float2 p0 = targetXZ;
                [unroll]
                for (int iter = 0; iter < 2; iter++)
                {
                    HydroWaveDisplacement d = EvaluateHydroGerstnerWaves(p0, time, atten);
                    p0 = targetXZ - d.offset.xz;
                }
                return _HydroBaseWaterLevel + EvaluateHydroGerstnerWaves(p0, time, atten).offset.y;
            }
            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = input.texcoord;
                int eyeIdx = 0;
                #if defined(UNITY_STEREO_INSTANCING_ENABLED) || defined(UNITY_SINGLE_PASS_STEREO) || defined(UNITY_STEREO_MULTIVIEW_ENABLED)
                    eyeIdx = unity_StereoEyeIndex;
                #endif
                float3 camPosWS = _HydroEyePos[eyeIdx].xyz;
                float3 camFwdWS = _HydroEyeFwd[eyeIdx].xyz;
                float3 nearPosWS = lerp(
                    lerp(_HydroNearBL[eyeIdx].xyz, _HydroNearBR[eyeIdx].xyz, uv.x),
                    lerp(_HydroNearTL[eyeIdx].xyz, _HydroNearTR[eyeIdx].xyz, uv.x),
                    uv.y);
                float lensWaveY = EvaluateLensWaveHeightExact(nearPosWS.xz, _HydroWaterTime);
                float lensSubmersion = lensWaveY - nearPosWS.y;
                float underwaterMask = smoothstep(-0.008, 0.008, lensSubmersion);
                float meniscusBand = exp(-abs(lensSubmersion) * 75.0);
                if (underwaterMask < 0.001 && meniscusBand < 0.005)
                {
                    return SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_LinearClamp, uv);
                }
                float2 distortOffset = float2(
                    sin(uv.y * 16.0 + _HydroWaterTime * 2.1) * cos(uv.x * 11.0 - _HydroWaterTime * 1.4),
                    cos(uv.x * 14.0 + _HydroWaterTime * 1.8)
                ) * _UnderwaterDistortion * underwaterMask * saturate(lensSubmersion * 4.0);
                float2 sampleUV = saturate(uv + distortOffset);
                float3 sampleNearWS = lerp(
                    lerp(_HydroNearBL[eyeIdx].xyz, _HydroNearBR[eyeIdx].xyz, sampleUV.x),
                    lerp(_HydroNearTL[eyeIdx].xyz, _HydroNearTR[eyeIdx].xyz, sampleUV.x),
                    sampleUV.y);
                float sampleSub = lensWaveY - sampleNearWS.y;
                if (sampleSub <= 0.0)
                {
                    sampleUV = uv;
                }
                float3 origColor = SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_LinearClamp, uv).rgb;
                float3 sceneColor = SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_LinearClamp, sampleUV).rgb;
                float rawDepth = SampleSceneDepth(sampleUV);
                float3 rayVec = nearPosWS - camPosWS;
                float rayForward = max(1e-5, dot(rayVec, camFwdWS));
                float eyeDepth = LinearEyeDepth(rawDepth, _ZBufferParams);
                float3 scenePosWS = camPosWS + rayVec * (eyeDepth / rayForward);
                float worldDist = length(scenePosWS - camPosWS);
                float3 viewDirWS = normalize(rayVec);
                #if UNITY_REVERSED_Z
                    bool isSky = rawDepth <= 0.0001;
                #else
                    bool isSky = rawDepth >= 0.9999;
                #endif
                Light mainLight = GetMainLight();
                float3 sunDir = normalize(mainLight.direction);
                float visMeters = _UnderwaterVisibilityMeters > 0.1 ? _UnderwaterVisibilityMeters : 16.0;
                float clarityFactor = 16.0 / max(1.0, visMeters);
                float camDepth = max(0.0, lensWaveY - camPosWS.y);
                bool lookingUpAtSurface = viewDirWS.y > 0.015;
                float distToSurface = lookingUpAtSurface ? (camDepth / max(0.025, viewDirWS.y)) : 1e5;
                bool pixelAboveWater = isSky ? lookingUpAtSurface : (scenePosWS.y > lensWaveY - 0.02);
                float waterTravelDist = pixelAboveWater
                    ? (isSky ? distToSurface : min(worldDist, distToSurface))
                    : (isSky ? max(visMeters * 3.5, 60.0) : worldDist);
                float targetDepth = pixelAboveWater
                    ? 0.0
                    : (isSky ? (camDepth + 20.0) : max(0.0, lensWaveY - scenePosWS.y));
                float avgDepth = 0.5 * (camDepth + targetDepth);
                float3 verticalLightRGB = exp(-camDepth * float3(0.24, 0.085, 0.042) * clamp(clarityFactor, 0.45, 3.0));
                float depthAmbientScale = lerp(0.035, 1.0, exp(-camDepth * 0.068 * clamp(clarityFactor * 0.8, 0.5, 2.5)));
                if (!isSky && !pixelAboveWater && _UnderwaterCausticsIntensity > 0.001)
                {
                    float pixelSubmersion = _HydroBaseWaterLevel - scenePosWS.y;
                    if (pixelSubmersion > 0.05)
                    {
                        float3 dpdx = ddx(scenePosWS);
                        float3 dpdy = ddy(scenePosWS);
                        float3 geomNormal = normalize(cross(dpdx, dpdy));
                        if (dot(geomNormal, -viewDirWS) < 0.0)
                        {
                            geomNormal = -geomNormal;
                        }
                        float sunFacing = saturate(geomNormal.y * 0.85 + saturate(dot(geomNormal, sunDir)) * 0.35);
                        float causticWeight = lerp(0.08, 1.0, smoothstep(0.05, 0.65, sunFacing));
                        float2 causticXZ = scenePosWS.xz - sunDir.xz * (pixelSubmersion / max(0.25, abs(sunDir.y)));
                        float3 caustics = EvaluateChromaticCaustics(causticXZ, _HydroWaterTime, _HydroFlowVelocity.xz);
                        float depthFade = exp(-pixelSubmersion * (0.095 * clamp(clarityFactor, 0.5, 3.5))) * smoothstep(0.05, 0.45, pixelSubmersion);
                        float distFade = exp(-waterTravelDist * (2.6 / max(0.8, visMeters)));
                        sceneColor += caustics * mainLight.color * (_UnderwaterCausticsIntensity * causticWeight * depthFade * distFade * 0.78);
                    }
                }
                float effectiveDist = waterTravelDist;
                float3 horizontalTrans = exp(-effectiveDist * max(0.001, _UnderwaterAbsorption.xyz) * 0.38);
                float3 depthColorFilter = lerp(float3(0.05, 0.14, 0.24), float3(1.0, 1.0, 1.0), exp(-avgDepth * float3(0.18, 0.065, 0.032) * clamp(clarityFactor, 0.5, 2.5)));
                float3 totalTransmittance = lerp(horizontalTrans * depthColorFilter, horizontalTrans, pixelAboveWater ? 0.65 : 0.0);
                float upwardLook = smoothstep(0.25, 0.78, viewDirWS.y);
                float depthHazeBoost = 1.0 + camDepth * 0.035;
                float fogDensity = (2.6 / max(0.8, visMeters)) * depthHazeBoost * lerp(1.0, 0.45, upwardLook);
                float fogFactor = 1.0 - exp(-effectiveDist * fogDensity);
                float3 shallowScatter = _UnderwaterShallowColor.rgb * verticalLightRGB * 0.52;
                float3 deepScatter = _UnderwaterFogColor.rgb * lerp(0.06, 1.0, exp(-camDepth * 0.055));
                float3 depthFogColor = lerp(deepScatter, shallowScatter, upwardLook * 0.65 * exp(-camDepth * 0.06)) * max(0.04, depthAmbientScale);
                float3 sunLitFog = depthFogColor * (0.55 + 0.45 * saturate(mainLight.color.r * 0.3 + mainLight.color.g * 0.6 + mainLight.color.b * 0.1));
                float sunDot = saturate(dot(viewDirWS, sunDir));
                float sunScatter = pow(sunDot, 7.0) * 0.35 + pow(sunDot, 36.0) * 0.55;
                float3 mieGlow = mainLight.color * verticalLightRGB * lerp(_UnderwaterShallowColor.rgb, float3(0.75, 0.95, 1.0), 0.5) * sunScatter * depthAmbientScale * saturate(fogFactor * 1.4 + 0.2);
                float3 underwaterResult = lerp(sceneColor * totalTransmittance, sunLitFog, saturate(fogFactor)) + mieGlow;
                float3 finalColor = lerp(origColor, underwaterResult, underwaterMask);
                if (meniscusBand > 0.005)
                {
                    float rimHighlight = pow(saturate(dot(viewDirWS, sunDir) * 0.5 + 0.5), 3.0) * 0.45;
                    float3 meniscusColor = lerp(_UnderwaterFogColor.rgb * 0.55, _UnderwaterShallowColor.rgb + mainLight.color * rimHighlight, 0.45);
                    finalColor = lerp(finalColor, meniscusColor, saturate(meniscusBand * 0.78));
                }
                return half4(finalColor, 1.0h);
            }
            ENDHLSL
        }
    }
    FallBack Off
}
