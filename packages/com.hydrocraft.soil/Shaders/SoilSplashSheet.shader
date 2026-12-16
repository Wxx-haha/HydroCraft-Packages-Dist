Shader "HydroCraft/Wheel Splash Sheet"
{
    Properties
    {
        _MainTex ("Torn water membrane (RGBA)", 2D) = "white" {}
        _Tint ("Water tint", Color) = (0.48,0.53,0.46,0.78)
        [HideInInspector] _Flight ("Age, lifetime, seed, strength", Vector) = (0,1,0,0)
        [HideInInspector] _Launch ("Outward speed, lift, side", Vector) = (1,1,1,0)
        [HideInInspector] _WaterLevel ("Water level", Float) = 0
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent+10" "RenderType"="Transparent" }
        Pass
        {
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_fog
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
            CBUFFER_START(UnityPerMaterial)
            half4 _Tint;
            float4 _Flight, _Launch;
            float _WaterLevel;
            CBUFFER_END
            struct Attributes { float4 positionOS:POSITION; float2 uv:TEXCOORD0; };
            struct Varyings { float4 positionCS:SV_POSITION; float3 positionWS:TEXCOORD0; float2 uv:TEXCOORD1; half fog:TEXCOORD2; };
            float Hash(float2 p) { return frac(sin(dot(p,float2(127.1,311.7)))*43758.5453); }
            float Noise(float2 p)
            {
                float2 i=floor(p), f=frac(p); f=f*f*(3-2*f);
                float lower=lerp(Hash(i),Hash(i+float2(1,0)),f.x);
                float upper=lerp(Hash(i+float2(0,1)),Hash(i+1),f.x);
                return lerp(lower,upper,f.y);
            }
            Varyings Vert(Attributes a)
            {
                Varyings o;
                float u=a.uv.x, v=a.uv.y, age=_Flight.x;
                float angle=(u-0.5)*(1.25+frac(_Flight.z)*0.8)+_Launch.w;
                float variation=1+0.09*sin(u*15+_Flight.z)+0.04*sin(u*31-_Flight.z*2);
                float radialSpeed=_Launch.x*lerp(0.18,1.12,v)*variation;
                float rise=_Launch.y*(0.12+0.98*sin(v*2.12))*(1+0.06*sin(u*19+_Flight.z));
                float3 p=float3(cos(angle)*radialSpeed*age*_Launch.z,
                    rise*age-4.905*age*age,
                    sin(angle)*radialSpeed*age+(u-0.5)*0.12);
                o.positionWS=TransformObjectToWorld(p);
                o.positionCS=TransformWorldToHClip(o.positionWS);
                o.uv=float2(lerp(u,1-u,step(0.5,frac(_Flight.z))),v);
                o.fog=ComputeFogFactor(o.positionCS.z);
                return o;
            }
            half4 Frag(Varyings i):SV_Target
            {
                clip(i.positionWS.y-_WaterLevel);
                float age=_Flight.x/max(0.01,_Flight.y);
                half4 membrane=SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,i.uv);
                float holes=Noise(i.uv*float2(31,24)+_Flight.z);
                float dissolve=smoothstep(age*0.45-0.2,age*0.45,holes);
                float fade=smoothstep(0,0.06,age)*(1-smoothstep(0.7,1,age));
                float waterline=saturate((i.positionWS.y-_WaterLevel)*35);
                float luminance=dot(membrane.rgb,float3(0.22,0.71,0.07));
                half alpha=sqrt(membrane.a)*dissolve*fade*waterline*_Flight.w*_Tint.a;
                alpha*=lerp(0.45,1,saturate(luminance*1.3));
                clip(alpha-0.004);
                Light light=GetMainLight();
                half3 normal=normalize(cross(ddy(i.positionWS),ddx(i.positionWS)));
                half3 view=GetWorldSpaceNormalizeViewDir(i.positionWS);
                normal*=dot(normal,view)<0?-1:1;
                half fresnel=0.04+0.96*pow(1-saturate(dot(normal,view)),4);
                half3 reflection=GlossyEnvironmentReflection(reflect(-view,normal),i.positionWS,0.12,1);
                half glint=pow(saturate(dot(normal,normalize(light.direction+view))),80);
                half3 color=lerp(_Tint.rgb*0.35,reflection,0.2+fresnel*0.65);
                color=lerp(color,half3(0.86,0.90,0.85),pow(saturate(luminance),2)*0.6);
                color+=glint*light.color*0.75;
                alpha*=0.55+fresnel*0.35+saturate(luminance)*0.25;
                return half4(MixFog(color,i.fog),alpha);
            }
            ENDHLSL
        }
    }
}
