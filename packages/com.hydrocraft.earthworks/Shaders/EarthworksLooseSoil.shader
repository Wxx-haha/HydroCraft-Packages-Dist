Shader "HydroCraft/Earthworks Loose Soil"
{
    Properties
    {
        _BaseColor("Fallback Soil Color", Color) = (0.44, 0.32, 0.19, 1)
        _DetailScale("Clod Relief Scale", Range(0.3, 4.0)) = 1.45
        _DetailStrength("Clod Relief Strength", Range(0.0, 2.5)) = 1.35
        _ScrollOffset("Rolling UV Scroll", Vector) = (0, 0, 0, 0)
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" }
        Pass
        {
            Tags { "LightMode"="UniversalForward" }
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float4 _BaseColor;
            float4 _ScrollOffset;
            float _DetailScale;
            float _DetailStrength;
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 color      : COLOR;
                float2 uv         : TEXCOORD0;
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 worldPos   : TEXCOORD0;
                float3 normalWS   : TEXCOORD1;
                float3 localPos   : TEXCOORD2;
                float4 color      : COLOR;
                float  fogFactor  : TEXCOORD3;
            };
            Varyings vert(Attributes v)
            {
                Varyings o;
                o.worldPos = TransformObjectToWorld(v.positionOS.xyz);
                o.positionCS = TransformWorldToHClip(o.worldPos);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                o.localPos = v.positionOS.xyz;
                o.color = v.color;
                o.fogFactor = ComputeFogFactor(o.positionCS.z);
                return o;
            }
            float hash13(float3 p)
            {
                p = frac(p * 0.1031);
                p += dot(p, p.zyx + 31.32);
                return frac((p.x + p.y) * p.z);
            }
            float4 noise3Grad(float3 p)
            {
                float3 i = floor(p);
                float3 f = frac(p);
                float3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
                float3 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
                float a  = hash13(i);
                float b  = hash13(i + float3(1, 0, 0));
                float c  = hash13(i + float3(0, 1, 0));
                float d  = hash13(i + float3(1, 1, 0));
                float e  = hash13(i + float3(0, 0, 1));
                float f1 = hash13(i + float3(1, 0, 1));
                float g  = hash13(i + float3(0, 1, 1));
                float h  = hash13(i + float3(1, 1, 1));
                float k0 = a;
                float k1 = b - a;
                float k2 = c - a;
                float k3 = e - a;
                float k4 = a - b - c + d;
                float k5 = a - c - e + g;
                float k6 = a - b - e + f1;
                float k7 = -a + b + c - d + e - f1 - g + h;
                float val = k0 + k1 * u.x + k2 * u.y + k3 * u.z
                          + k4 * u.x * u.y + k5 * u.y * u.z + k6 * u.z * u.x
                          + k7 * u.x * u.y * u.z;
                float3 grad = du * float3(
                    k1 + k4 * u.y + k6 * u.z + k7 * u.y * u.z,
                    k2 + k5 * u.z + k4 * u.x + k7 * u.z * u.x,
                    k3 + k6 * u.x + k5 * u.y + k7 * u.x * u.y);
                return float4(val, grad);
            }
            half4 frag(Varyings v) : SV_Target
            {
                float3 n = normalize(v.normalWS);
                float3 sampleP = (v.localPos + _ScrollOffset.xyz) * _DetailScale;
                float4 n1 = noise3Grad(sampleP * 3.2);
                float4 n2 = noise3Grad(sampleP * 9.8);
                float4 n3 = noise3Grad(sampleP * 26.0);
                float hMean = n1.x * 0.54 + n2.x * 0.30 + n3.x * 0.16;
                float3 gradLS = n1.yzw * (0.54 * 3.2) + n2.yzw * (0.30 * 9.8) + n3.yzw * (0.16 * 26.0);
                float3 gradWS = TransformObjectToWorldDir(gradLS, false);
                float3 gradTangent = gradWS - n * dot(gradWS, n);
                n = normalize(n - gradTangent * (_DetailStrength * 0.088 * _DetailScale));
                float3 albedo = (v.color.a > 0.01 ? v.color.rgb : _BaseColor.rgb);
                float grain = hash13(floor(sampleP * 52.0));
                float clodShade = lerp(0.58, 1.24, smoothstep(0.24, 0.76, hMean));
                albedo *= clodShade * (0.78 + grain * 0.22);
                Light mainLight = GetMainLight(TransformWorldToShadowCoord(v.worldPos));
                float ndl = saturate(dot(n, mainLight.direction));
                float3 lit = albedo * (SampleSH(n) * 0.85 + mainLight.color * (0.14 + ndl * 0.86) * lerp(0.32, 1.0, mainLight.shadowAttenuation));
                return half4(MixFog(lit, v.fogFactor), 1.0);
            }
            ENDHLSL
        }
        UsePass "Universal Render Pipeline/Lit/ShadowCaster"
        UsePass "Universal Render Pipeline/Lit/DepthOnly"
    }
}
