Shader "HydroCraft/Layered Soil"
{
    Properties
    {
        _BaseColor("Uninitialized surface", Color) = (.25,.18,.1,1)
        _RockColor("Bedrock", Color) = (.3,.32,.33,1)
        _SoilReady("Column data available", Int) = 0
        _DetailScale("Relief frequency", Range(.2,4)) = 1
        _DetailStrength("Relief depth", Range(0,3)) = 1
        _PitShade("Excavation darkening", Range(0,2)) = 1
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry-100" "TerrainCompatible"="True" }
        Pass
        {
            Tags { "LightMode"="UniversalForward" }
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            StructuredBuffer<float4> _SoilColumns;
            float4 _SoilGrid, _SoilOrigin, _BaseColor, _RockColor;
            float _DetailScale, _DetailStrength, _PitShade;
            int _SoilStride, _SoilReady;
            struct A { float4 positionOS:POSITION; float3 normalOS:NORMAL; };
            struct V { float4 positionCS:SV_POSITION; float3 world:TEXCOORD0; float3 normal:TEXCOORD1; float fog:TEXCOORD2; };
            V vert(A v)
            {
                V o; o.world=TransformObjectToWorld(v.positionOS.xyz);
                o.positionCS=TransformWorldToHClip(o.world); o.normal=TransformObjectToWorldNormal(v.normalOS);
                o.fog=ComputeFogFactor(o.positionCS.z); return o;
            }
            float hash(float3 p)
            {
                p=frac(p*.1031); p+=dot(p,p.zyx+31.32); return frac((p.x+p.y)*p.z);
            }
            int column(int2 p)
            {
                p=clamp(p,int2(0,0),(int2)_SoilGrid.xy-1);
                return (p.y*(int)_SoilGrid.x+p.x)*_SoilStride;
            }
            float3 columnColor(int index,float height)
            {
                int count=(int)_SoilColumns[index].y;
                float3 color=_RockColor.rgb;
                for(int l=1;l<=count;l++)
                {
                    float4 layer=_SoilColumns[index+l];
                    color=layer.rgb;
                    if(height<=layer.w+.008) break;
                }
                return color;
            }
            float noise(float2 p)
            {
                float2 i=floor(p),f=frac(p);f=f*f*(3-2*f);
                return lerp(lerp(hash(float3(i,0)),hash(float3(i+float2(1,0),0)),f.x),
                    lerp(hash(float3(i+float2(0,1),0)),hash(float3(i+1,0)),f.x),f.y);
            }
            float noise3(float3 p)
            {
                float3 i=floor(p),f=frac(p);f=f*f*(3-2*f);
                return lerp(
                    lerp(lerp(hash(i),hash(i+float3(1,0,0)),f.x),lerp(hash(i+float3(0,1,0)),hash(i+float3(1,1,0)),f.x),f.y),
                    lerp(lerp(hash(i+float3(0,0,1)),hash(i+float3(1,0,1)),f.x),lerp(hash(i+float3(0,1,1)),hash(i+float3(1,1,1)),f.x),f.y),
                    f.z);
            }
            float relief(float3 p)
            {
                p*=_DetailScale;
                return noise3(p*2.3)*.50+noise3(p*6.7)*.26+noise3(p*18.0)*.15+noise3(p*52.0)*.09;
            }
            const float RELIEF_DEPTH=.11;
            float3 reliefNormal(float3 n,float3 p,float strength,out float height)
            {
                float3 up=abs(n.z)<.99?float3(0,0,1):float3(1,0,0);
                float3 t=normalize(cross(n,up)),b=cross(n,t);
                const float e=.0025;
                float h1=relief(p+t*e),h2=relief(p-t*e),h3=relief(p+b*e),h4=relief(p-b*e);
                height=(h1+h2+h3+h4)*.25;
                float2 d=float2(h1-h2,h3-h4)/(2*e);
                return normalize(n-(t*d.x+b*d.y)*(strength*RELIEF_DEPTH));
            }
            half4 frag(V v):SV_Target
            {
                float3 n=normalize(v.normal);
                float3 color=_BaseColor.rgb;
                float disturbed=0;
                float cavity=0;
                if(_SoilReady!=0)
                {
                    float2 uv=(v.world.xz-_SoilOrigin.xz)/_SoilGrid.zw;
                    int2 p=(int2)floor(uv);
                    int indices[4]={column(p),column(p+int2(1,0)),column(p+int2(0,1)),column(p+int2(1,1))};
                    float2 f=frac(uv);
                    float weights[4]={(1-f.x)*(1-f.y),f.x*(1-f.y),(1-f.x)*f.y,f.x*f.y};
                    float section=v.world.y+(noise(v.world.xz*5.3+v.world.y*3.1)-.5)*.26
                        +(noise(v.world.xz*19.0+v.world.y*7.0)-.5)*.04;
                    float3 sum=0;float total=0;
                    for(int k=0;k<4;k++)
                    {
                        float w=weights[k]*max(.001,saturate((_SoilColumns[indices[k]].x-v.world.y)*20+.6));
                        sum+=columnColor(indices[k],section)*w;total+=w;
                        disturbed+=_SoilColumns[indices[k]].w*weights[k];
                    }
                    color=sum/max(total,.00001);
                    float around=(_SoilColumns[column(p+int2(3,0))].x+_SoilColumns[column(p+int2(-3,0))].x
                        +_SoilColumns[column(p+int2(0,3))].x+_SoilColumns[column(p+int2(0,-3))].x)*.125
                        +(_SoilColumns[column(p+int2(7,0))].x+_SoilColumns[column(p+int2(-7,0))].x
                        +_SoilColumns[column(p+int2(0,7))].x+_SoilColumns[column(p+int2(0,-7))].x)*.125;
                    cavity=saturate((around-v.world.y)*2.6)*_PitShade;
                }
                float loose=saturate(disturbed);
                float reliefHeight;
                n=reliefNormal(n,v.world,lerp(.55,1.55,loose)*_DetailStrength,reliefHeight);
                color*=lerp(.66,1.26,smoothstep(.28,.72,reliefHeight));
                float grain=hash(floor(v.world*55));
                float patches=noise(v.world.xz*3.8+v.world.y*.7);
                float coarse=noise(v.world.xz*.7);
                color*=lerp(.74+grain*.14+patches*.18+coarse*.14,.62+grain*.26+patches*.26+coarse*.20,loose);
                color*=1-cavity*.20;
                Light light=GetMainLight(TransformWorldToShadowCoord(v.world));
                float diffuse=saturate(dot(n,light.direction));
                float3 lit=color*(SampleSH(n)*.85*(1-cavity*.42)+light.color*(.12+diffuse*.88)*lerp(.3,1,light.shadowAttenuation)*(1-cavity*.32));
                return half4(MixFog(lit,v.fog),1);
            }
            ENDHLSL
        }
        UsePass "Universal Render Pipeline/Lit/ShadowCaster"
        UsePass "Universal Render Pipeline/Lit/DepthOnly"
    }
}
