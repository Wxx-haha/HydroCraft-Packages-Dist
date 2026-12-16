Shader "HydroCraft/Soil Water Spray"
{
    Properties
    {
        _MainTex ("Broken water (RGBA)", 2D) = "white" {}
        _UseSplashTexture ("Textured water fragments", Range(0,1)) = 0
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        Pass
        {
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
            CBUFFER_START(UnityPerMaterial)
            half _UseSplashTexture;
            CBUFFER_END
            struct Attributes { float4 positionOS:POSITION; float2 uv:TEXCOORD0; half4 color:COLOR; };
            struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; half4 color:COLOR; half fog:TEXCOORD1; };
            Varyings Vert(Attributes a)
            {
                Varyings o; o.positionCS=TransformObjectToHClip(a.positionOS.xyz); o.uv=a.uv;
                o.color=a.color; o.fog=ComputeFogFactor(o.positionCS.z); return o;
            }
            half4 Frag(Varyings i):SV_Target
            {
                half2 p=(i.uv-0.5)*2;
                half r2=dot(p,p);
                half a=1-smoothstep(0.4,1,r2);
                half glint=pow(saturate(1-length(p-half2(-0.28,0.3))),10);
                half3 color=i.color.rgb*0.72+glint*0.8;
                half4 water=SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,i.uv);
                color=lerp(color,i.color.rgb*0.65+water.rgb*0.4,_UseSplashTexture);
                half alpha=lerp(a*(0.55+glint*0.45),sqrt(water.a),_UseSplashTexture);
                return half4(MixFog(color,i.fog),i.color.a*alpha);
            }
            ENDHLSL
        }
    }
}
