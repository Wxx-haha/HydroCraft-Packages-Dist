Shader "HydroCraft/Hidden/WaterInteractionSim"
{
    Properties
    {
        _MainTex ("Previous Sim State", 2D) = "black" {}
    }
    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        Pass
        {
            Name "HydroCraftInteractionSimStep"
            ZTest Always
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #define HYDROCRAFT_MAX_STAMPS 32
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            float4 _MainTex_TexelSize;
            float4 _SimWorldRect;
            float4 _SimStepParams;
            float4 _SimFoamParams;
            float _SimDtRatio;
            int _StampCount;
            float4 _StampPosExtents[HYDROCRAFT_MAX_STAMPS];
            float4 _StampRotShape[HYDROCRAFT_MAX_STAMPS];
            float4 _StampKinematics[HYDROCRAFT_MAX_STAMPS];
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };
            Varyings Vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv;
                return output;
            }
            float4 SampleSafe(float2 uv)
            {
                if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
                {
                    return float4(0.0, 0.0, 0.0, 0.0);
                }
                return SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv);
            }
            float EvaluateShapeSDF(float2 localXZ, float2 halfExt, float shapeType)
            {
                if (shapeType < 0.5)
                {
                    float r = max(0.12, halfExt.x);
                    return length(localXZ) - r;
                }
                else if (shapeType < 1.5)
                {
                    float cornerR = min(0.04, min(halfExt.x, halfExt.y) * 0.2);
                    float2 b = max(float2(0.06, 0.06), halfExt - cornerR);
                    float2 q = abs(localXZ) - b;
                    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - cornerR;
                }
                else
                {
                    float halfL = max(0.25, halfExt.y);
                    float halfW = max(0.15, halfExt.x);
                    float bowT = saturate(localXZ.y / halfL);
                    float localHalfW = halfW * lerp(1.0, 0.14, bowT * bowT);
                    float2 q = abs(localXZ) - float2(localHalfW, halfL);
                    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
                }
            }
            float2 EvaluateShapeNormalLocal(float2 localXZ, float2 halfExt, float shapeType)
            {
                float eps = 0.03;
                float dx = EvaluateShapeSDF(localXZ + float2(eps, 0.0), halfExt, shapeType)
                         - EvaluateShapeSDF(localXZ - float2(eps, 0.0), halfExt, shapeType);
                float dz = EvaluateShapeSDF(localXZ + float2(0.0, eps), halfExt, shapeType)
                         - EvaluateShapeSDF(localXZ - float2(0.0, eps), halfExt, shapeType);
                float2 g = float2(dx, dz);
                float len = length(g);
                return len > 1e-5 ? g / len : float2(0.0, 1.0);
            }
            float4 Frag(Varyings input) : SV_Target
            {
                float2 uv = input.uv;
                float2 prevUV = uv + _SimStepParams.xy;
                float2 texel = _MainTex_TexelSize.xy;
                float4 center = SampleSafe(prevUV);
                float hCurr = center.r;
                float vCurr = center.g;
                float4 sL  = SampleSafe(prevUV + float2(-texel.x,  0.0));
                float4 sR  = SampleSafe(prevUV + float2( texel.x,  0.0));
                float4 sD  = SampleSafe(prevUV + float2( 0.0, -texel.y));
                float4 sU  = SampleSafe(prevUV + float2( 0.0,  texel.y));
                float hDL = SampleSafe(prevUV + float2(-texel.x, -texel.y)).r;
                float hDR = SampleSafe(prevUV + float2( texel.x, -texel.y)).r;
                float hUL = SampleSafe(prevUV + float2(-texel.x,  texel.y)).r;
                float hUR = SampleSafe(prevUV + float2( texel.x,  texel.y)).r;
                float lapH = 0.80 * (sL.r + sR.r + sD.r + sU.r) + 0.20 * (hDL + hDR + hUL + hUR) - 4.0 * hCurr;
                float lapV = 0.25 * (sL.g + sR.g + sD.g + sU.g) - vCurr;
                float c2 = min(0.18, max(0.005, _SimStepParams.z));
                float damping = clamp(_SimStepParams.w, 0.85, 0.992);
                float dt60 = _SimDtRatio > 0.01 ? clamp(_SimDtRatio, 0.20, 1.0) : 1.0;
                float vNext = (vCurr + (c2 * lapH + 0.11 * lapV) * dt60) * damping;
                float hNext = (hCurr + vNext * dt60) * lerp(1.0, damping, 0.35);
                float2 foamPrevUV = prevUV - _SimFoamParams.yz * _SimFoamParams.w * _SimWorldRect.w;
                float fC = SampleSafe(foamPrevUV).b;
                float fSpread = 0.25 * (
                    SampleSafe(foamPrevUV + float2(-texel.x,  0.0)).b +
                    SampleSafe(foamPrevUV + float2( texel.x,  0.0)).b +
                    SampleSafe(foamPrevUV + float2( 0.0, -texel.y)).b +
                    SampleSafe(foamPrevUV + float2( 0.0,  texel.y)).b);
                float foamAdvected = lerp(fC, fSpread, 0.14 * dt60);
                float foamNext = max(0.0, foamAdvected * saturate(_SimFoamParams.x) - 0.0005 * dt60);
                float2 worldXZ = _SimWorldRect.xy + uv * _SimWorldRect.z;
                float spatialEddy = 0.78 + 0.22 * sin(worldXZ.x * 2.6 + worldXZ.y * 1.9) * cos(worldXZ.x * 1.5 - worldXZ.y * 2.8);
                int count = min(_StampCount, HYDROCRAFT_MAX_STAMPS);
                [loop]
                for (int i = 0; i < count; i++)
                {
                    float4 pe = _StampPosExtents[i];
                    float4 rs = _StampRotShape[i];
                    float4 kin = _StampKinematics[i];
                    float2 deltaWorld = worldXZ - pe.xy;
                    float maxR = length(pe.zw) + 1.35;
                    if (dot(deltaWorld, deltaWorld) > maxR * maxR)
                    {
                        continue;
                    }
                    float cY = rs.x;
                    float sY = rs.y;
                    float2 localXZ = float2(
                        deltaWorld.x * cY - deltaWorld.y * sY,
                        deltaWorld.x * sY + deltaWorld.y * cY);
                    float sd = EvaluateShapeSDF(localXZ, pe.zw, rs.z);
                    if (sd > 1.25)
                    {
                        continue;
                    }
                    float pressMask = saturate(rs.w);
                    float interiorMask = smoothstep(0.04, -0.14, sd);
                    float collarBand = exp(-pow((sd - 0.16) / 0.22, 2.0));
                    float rimBand = exp(-pow(sd / 0.16, 2.0));
                    float tightFoamBand = exp(-pow((sd - 0.03) / 0.095, 2.0));
                    float sternTrailBand = exp(-pow((sd - 0.05) / 0.145, 2.0));
                    if (pressMask > 0.01 && interiorMask > 0.001)
                    {
                        float dampMask = interiorMask * pressMask * 0.45 * dt60;
                        hNext = lerp(hNext, hNext * 0.72, dampMask);
                        vNext = lerp(vNext, vNext * 0.55, dampMask);
                    }
                    float plunge = kin.z;
                    if (abs(plunge) > 0.002)
                    {
                        float innerPress = smoothstep(0.06, -0.12, sd);
                        float squeezedRidge = exp(-pow((sd - 0.18) / 0.18, 2.0));
                        float shapePulse = plunge * (innerPress * 0.85 - squeezedRidge * 0.65) * dt60;
                        hNext += shapePulse * 0.60;
                        vNext += shapePulse * 0.32;
                        foamNext = max(foamNext, kin.w * (tightFoamBand * 0.75 + squeezedRidge * 0.32) * spatialEddy);
                    }
                    float2 velWorld = kin.xy;
                    float speed = length(velWorld);
                    if (speed > 0.15 && pressMask > 0.01)
                    {
                        float2 velLocal = float2(
                            velWorld.x * cY - velWorld.y * sY,
                            velWorld.x * sY + velWorld.y * cY);
                        float2 moveDirLocal = velLocal / speed;
                        float2 nOutLocal = EvaluateShapeNormalLocal(localXZ, pe.zw, rs.z);
                        float facing = dot(nOutLocal, moveDirLocal);
                        float speedFactor = smoothstep(0.15, 0.65, speed) * saturate(speed / 4.2);
                        float bowPush = max(0.0, facing) * collarBand;
                        float sternTrough = max(0.0, -facing) * rimBand;
                        float sideShoulder = (1.0 - abs(facing)) * collarBand * 0.20;
                        float wakeDelta = speedFactor * pressMask * dt60 * (bowPush * 0.19 - sternTrough * 0.15 + sideShoulder * 0.06);
                        hNext += wakeDelta * 0.65;
                        vNext += wakeDelta * 0.30;
                        float bowShoulderFoam = smoothstep(0.05, 0.78, facing) * tightFoamBand * 0.62;
                        float sternBoilFoam = smoothstep(0.05, 0.72, -facing) * sternTrailBand * 0.75;
                        float sideShearFoam = (1.0 - abs(facing)) * tightFoamBand * 0.16;
                        float wakeFoamMask = (bowShoulderFoam + sternBoilFoam + sideShearFoam) * speedFactor * spatialEddy;
                        foamNext = max(foamNext, kin.w * wakeFoamMask);
                    }
                    else if (pressMask > 0.05 && kin.w > 0.01)
                    {
                        foamNext = max(foamNext, kin.w * tightFoamBand * 0.10);
                    }
                }
                float edgeDist = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
                float sponge = smoothstep(0.0, 0.11, edgeDist);
                hNext = clamp(hNext * sponge, -0.95, 0.95);
                vNext = clamp(vNext * sponge, -0.75, 0.75);
                if (abs(hNext) < 0.0002 && abs(vNext) < 0.0002)
                {
                    hNext = 0.0;
                    vNext = 0.0;
                }
                foamNext = saturate(foamNext * sponge);
                return float4(hNext, vNext, foamNext, 1.0);
            }
            ENDHLSL
        }
    }
    FallBack Off
}
