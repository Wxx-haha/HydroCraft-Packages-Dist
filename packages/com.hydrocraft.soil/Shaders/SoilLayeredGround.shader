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
            float3 columnColor(int index,float height,bool fastTop)
            {
                int count=(int)_SoilColumns[index].y;
                if(count<=0) return _RockColor.rgb;
                if(fastTop) return _SoilColumns[index+count].rgb;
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
            float4 noise3Grad(float3 p)
            {
                float3 i=floor(p);
                float3 f=frac(p);
                float3 u=f*f*f*(f*(f*6.0-15.0)+10.0);
                float3 du=30.0*f*f*(f*(f-2.0)+1.0);
                float a=hash(i);
                float b=hash(i+float3(1,0,0));
                float c=hash(i+float3(0,1,0));
                float d=hash(i+float3(1,1,0));
                float e=hash(i+float3(0,0,1));
                float f1=hash(i+float3(1,0,1));
                float g=hash(i+float3(0,1,1));
                float h=hash(i+float3(1,1,1));
                float k0=a;
                float k1=b-a;
                float k2=c-a;
                float k3=e-a;
                float k4=a-b-c+d;
                float k5=a-c-e+g;
                float k6=a-b-e+f1;
                float k7=-a+b+c-d+e-f1-g+h;
                float val=k0+k1*u.x+k2*u.y+k3*u.z+k4*u.x*u.y+k5*u.y*u.z+k6*u.z*u.x+k7*u.x*u.y*u.z;
                float3 grad=du*float3(
                    k1+k4*u.y+k6*u.z+k7*u.y*u.z,
                    k2+k5*u.z+k4*u.x+k7*u.z*u.x,
                    k3+k6*u.x+k5*u.y+k7*u.x*u.y);
                return float4(val,grad);
            }
            const float RELIEF_DEPTH=.085;
            float3 reliefNormal(float3 n,float3 p,float strength,float camDist,out float height)
            {
                float3 ps=p*_DetailScale;
                float4 n1=noise3Grad(ps*2.3);
                float val=n1.x*.54;
                float3 grad=n1.yzw*(.54*2.3);
                float normWeight=.54;
                float midFade=saturate(1.0-(camDist-22.0)/18.0);
                if(midFade>.01)
                {
                    float4 n2=noise3Grad(ps*7.2);
                    float w2=.28*midFade;
                    val+=n2.x*w2;
                    grad+=n2.yzw*(w2*7.2);
                    normWeight+=w2;
                }
                float fineFade=saturate(1.0-(camDist-9.0)/12.0);
                if(fineFade>.01)
                {
                    float4 n3=noise3Grad(ps*21.0);
                    float w3=.18*fineFade;
                    val+=n3.x*w3;
                    grad+=n3.yzw*(w3*21.0);
                    normWeight+=w3;
                }
                height=val/max(normWeight,.001);
                float3 gradTangent=grad-n*dot(grad,n);
                return normalize(n-gradTangent*(strength*RELIEF_DEPTH*_DetailScale));
            }
            half4 frag(V v):SV_Target
            {
                float3 n=normalize(v.normal);
                float3 color=_BaseColor.rgb;
                float disturbed=0;
                float cavity=0;
                float camDist=length(_WorldSpaceCameraPos-v.world);
                if(_SoilReady!=0)
                {
                    float2 uv=(v.world.xz-_SoilOrigin.xz)/_SoilGrid.zw;
                    int2 p=(int2)floor(uv);
                    int indices[4]={column(p),column(p+int2(1,0)),column(p+int2(0,1)),column(p+int2(1,1))};
                    float2 f=frac(uv);
                    float weights[4]={(1-f.x)*(1-f.y),f.x*(1-f.y),(1-f.x)*f.y,f.x*f.y};
                    float h0=_SoilColumns[indices[0]].x, h1=_SoilColumns[indices[1]].x;
                    float h2=_SoilColumns[indices[2]].x, h3=_SoilColumns[indices[3]].x;
                    disturbed=_SoilColumns[indices[0]].w*weights[0]+_SoilColumns[indices[1]].w*weights[1]
                        +_SoilColumns[indices[2]].w*weights[2]+_SoilColumns[indices[3]].w*weights[3];
                    float maxColH=max(max(h0,h1),max(h2,h3));
                    bool nearFlatTop=(disturbed<.01)&&(abs(n.y)>.985)&&((maxColH-v.world.y)<.03);
                    if(nearFlatTop)
                    {
                        color=columnColor(indices[0],v.world.y,true)*weights[0]
                            +columnColor(indices[1],v.world.y,true)*weights[1]
                            +columnColor(indices[2],v.world.y,true)*weights[2]
                            +columnColor(indices[3],v.world.y,true)*weights[3];
                    }
                    else
                    {
                        float section=v.world.y+(noise(v.world.xz*5.3+v.world.y*3.1)-.5)*.26;
                        float colH[4]={h0,h1,h2,h3};
                        float3 sum=0;float total=0;
                        [unroll]
                        for(int k=0;k<4;k++)
                        {
                            float w=weights[k]*max(.001,saturate((colH[k]-v.world.y)*20+.6));
                            sum+=columnColor(indices[k],section,false)*w;total+=w;
                        }
                        color=sum/max(total,.00001);
                    }
                    if(_PitShade>.001 && (disturbed>.01 || abs(n.y)<.99))
                    {
                        float around=(_SoilColumns[column(p+int2(4,0))].x+_SoilColumns[column(p+int2(-4,0))].x
                            +_SoilColumns[column(p+int2(0,4))].x+_SoilColumns[column(p+int2(0,-4))].x)*.25;
                        cavity=saturate((around-v.world.y)*2.6)*_PitShade;
                    }
                }
                float loose=saturate(disturbed);
                float reliefHeight;
                n=reliefNormal(n,v.world,lerp(.55,1.55,loose)*_DetailStrength,camDist,reliefHeight);
                color*=lerp(.68,1.24,smoothstep(.28,.72,reliefHeight));
                float grain=hash(floor(v.world*55));
                float patches=noise(v.world.xz*3.8+v.world.y*.7);
                color*=lerp(.78+grain*.12+patches*.22,.65+grain*.24+patches*.30,loose);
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
