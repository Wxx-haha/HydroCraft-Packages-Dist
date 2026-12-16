Shader "HydroCraft/Wheel Splash Foam"
{
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent+11" "RenderType"="Transparent" }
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
            struct Attributes { float4 positionOS:POSITION; float2 uv:TEXCOORD0; half4 color:COLOR; };
            struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; half4 color:COLOR; half fog:TEXCOORD1; };
            Varyings Vert(Attributes a)
            {
                Varyings o; o.positionCS=TransformObjectToHClip(a.positionOS.xyz); o.uv=a.uv;
                o.color=a.color; o.fog=ComputeFogFactor(o.positionCS.z); return o;
            }
            float Hash(float2 p) { return frac(sin(dot(p,float2(127.1,311.7)))*43758.5453); }
            half4 Frag(Varyings i):SV_Target
            {
                float2 p=i.uv*2-1;
                float edge=1-smoothstep(0.45,0.95,length(p)+sin(p.x*13+p.y*7)*0.09);
                float2 cell=floor(i.uv*19), f=frac(i.uv*19)-0.5;
                float radius=0.16+Hash(cell)*0.25;
                float ring=1-smoothstep(0.03,0.11,abs(length(f)-radius));
                float clusters=smoothstep(0.35,0.75,Hash(floor(i.uv*7)));
                half alpha=edge*ring*clusters*i.color.a;
                return half4(MixFog(i.color.rgb,i.fog),alpha);
            }
            ENDHLSL
        }
    }
}
