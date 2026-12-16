Shader "HydroCraft/URP/WatercraftBilgeWater"
{
    Properties
    {
        _ShallowColor ("Bilge Water Color", Color) = (0.06, 0.36, 0.44, 0.78)
        _DeepColor ("Bilge Deep Color", Color) = (0.02, 0.14, 0.22, 0.90)
        _FoamColor ("Edge Slosh Foam", Color) = (0.90, 0.96, 0.99, 1.0)
        _FloodDepth ("Flood Depth (m)", Float) = 0.25
        _SloshEnergy ("Slosh Energy", Range(0, 2)) = 0.35
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
            "Queue" = "Transparent-200"
            "IgnoreProjector" = "True"
        }
        Pass
        {
            Name "BilgeWaterForward"
            Tags { "LightMode" = "UniversalForward" }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            float4 _ShallowColor;
            float4 _DeepColor;
            float4 _FoamColor;
            float _FloodDepth;
            float _SloshEnergy;
            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
                float2 uv : TEXCOORD2;
            };
            Varyings Vert(Attributes input)
            {
                Varyings output;
                float3 posOS = input.positionOS.xyz;
                float t = _Time.y;
                float amp = 0.012 + 0.028 * saturate(_SloshEnergy);
                float w1 = sin(posOS.x * 5.2 + t * 3.8) * cos(posOS.z * 3.4 - t * 2.9);
                float w2 = sin(posOS.z * 6.8 + posOS.x * 2.5 + t * 5.1) * 0.45;
                posOS.y += (w1 + w2) * amp;
                float3 posWS = TransformObjectToWorld(posOS);
                output.positionWS = posWS;
                output.normalWS = TransformObjectToWorldNormal(float3(0.0, 1.0, 0.0));
                output.uv = input.uv;
                output.positionCS = TransformWorldToHClip(posWS);
                return output;
            }
            half4 Frag(Varyings input) : SV_Target
            {
                float t = _Time.y;
                float2 p = input.uv * 7.5;
                float rx = cos(p.x * 2.3 + t * 3.4 + sin(p.y * 1.9 - t * 2.1)) * 0.14;
                float rz = sin(p.y * 2.7 - t * 3.1 + cos(p.x * 2.1 + t * 2.6)) * 0.14;
                float rippleGain = 0.65 + 0.85 * saturate(_SloshEnergy);
                float3 N = normalize(input.normalWS + float3(rx, 0.0, rz) * rippleGain);
                float3 V = GetWorldSpaceNormalizeViewDir(input.positionWS);
                Light mainLight = GetMainLight();
                float3 L = mainLight.direction;
                float3 H = normalize(L + V);
                float NdotL = saturate(dot(N, L));
                float NdotV = saturate(dot(N, V));
                float fresnel = saturate(0.04 + 0.96 * pow(1.0 - NdotV, 4.0));
                float spec = pow(saturate(dot(N, H)), 96.0) * 1.35;
                float depthT = saturate(_FloodDepth / 0.85);
                float4 baseCol = lerp(_ShallowColor, _DeepColor, depthT);
                float3 litWater = baseCol.rgb * (mainLight.color * (0.45 + 0.55 * NdotL) + SampleSH(N) * 0.55);
                half3 envRefl = GlossyEnvironmentReflection(reflect(-V, N), input.positionWS, 0.12h, 1.0h);
                float3 col = lerp(litWater, envRefl, fresnel * 0.65) + mainLight.color * spec;
                float edgeDist = min(min(input.uv.x, 1.0 - input.uv.x), min(input.uv.y, 1.0 - input.uv.y));
                float edgeFoam = (1.0 - smoothstep(0.0, 0.12, edgeDist)) * (0.28 + 0.55 * saturate(_SloshEnergy));
                col = lerp(col, _FoamColor.rgb * (mainLight.color * 0.7 + 0.35), saturate(edgeFoam));
                float alpha = saturate(baseCol.a + fresnel * 0.15 + edgeFoam * 0.2);
                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
    FallBack Off
}
