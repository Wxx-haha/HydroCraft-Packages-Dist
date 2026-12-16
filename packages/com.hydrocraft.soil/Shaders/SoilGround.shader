Shader "HydroCraft/Soil Ground"
{
    Properties
    {
        _BaseColor("Loose soil", Color) = (0.8,0.65,0.4,1)
        _RutColor("Compressed soil", Color) = (0.35,0.24,0.13,1)
        _PileColor("Displaced loose soil", Color) = (0.45,0.32,0.18,1)
        _Smoothness("Wet sheen", Range(0,1)) = 0.1
        _BaseMap("Base", 2D) = "white" {}
        _Cutoff("Cutoff", Float) = 0.5
        _Cull("Cull", Float) = 2
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" }
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode"="UniversalForward" }
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            CBUFFER_START(UnityPerMaterial)
            half4 _BaseColor, _RutColor, _PileColor;
            float4 _BaseMap_ST;
            half _Smoothness, _Cutoff, _Cull;
            CBUFFER_END
            struct Attributes { float4 positionOS:POSITION; float3 normalOS:NORMAL; half4 color:COLOR; };
            struct Varyings { float4 positionCS:SV_POSITION; float3 positionWS:TEXCOORD0; half3 normalWS:TEXCOORD1; half4 color:TEXCOORD2; half fog:TEXCOORD3; };
            Varyings Vert(Attributes a)
            {
                Varyings o;
                VertexPositionInputs p = GetVertexPositionInputs(a.positionOS.xyz);
                o.positionCS = p.positionCS; o.positionWS = p.positionWS;
                o.normalWS = TransformObjectToWorldNormal(a.normalOS);
                o.color = a.color; o.fog = ComputeFogFactor(p.positionCS.z); return o;
            }
            half4 Frag(Varyings i):SV_Target
            {
                half3 n = normalize(i.normalWS);
                Light light = GetMainLight(TransformWorldToShadowCoord(i.positionWS));
                half rut = saturate(max(i.color.b, i.color.g * 1.8 + i.color.r * 0.3));
                float noise = frac(sin(dot(floor(i.positionWS.xz * 36), float2(127.1,311.7))) * 43758.5453);
                half3 albedo = lerp(lerp(_BaseColor.rgb, _RutColor.rgb, rut), _PileColor.rgb, i.color.a) * (0.93 + noise * 0.14);
                half3 ambient = max(SampleSH(n), half3(0.17,0.18,0.2));
                half diffuse = saturate(dot(n,light.direction));
                half3 h = normalize(light.direction + GetWorldSpaceNormalizeViewDir(i.positionWS));
                half spec = pow(saturate(dot(n,h)), lerp(16,160,_Smoothness)) * _Smoothness * (0.12 + rut * 0.3);
                half3 col = albedo * (ambient + diffuse * light.color * light.shadowAttenuation)
                    + spec * light.color * light.shadowAttenuation;
                return half4(MixFog(col,i.fog),1);
            }
            ENDHLSL
        }
        UsePass "Universal Render Pipeline/Lit/ShadowCaster"
        UsePass "Universal Render Pipeline/Lit/DepthOnly"
    }
}
