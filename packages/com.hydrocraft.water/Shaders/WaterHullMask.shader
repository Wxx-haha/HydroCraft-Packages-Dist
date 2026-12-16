Shader "HydroCraft/URP/WaterHullMask"
{
    Properties
    {
        _HydroHullMaskStencilRef ("Stencil Reference Bit", Int) = 64
        _HydroHullMaskStencilWrite ("Stencil Write Mask", Int) = 0
        _ZWrite ("Depth Write", Float) = 1
        [Enum(UnityEngine.Rendering.CullMode)] _CullMode ("Cull Mode", Float) = 2
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
            "Queue" = "Transparent-150"
            "IgnoreProjector" = "True"
        }
        Pass
        {
            Name "HydroCraftHullMask"
            Tags { "LightMode" = "UniversalForward" }
            ColorMask 0
            ZWrite [_ZWrite]
            ZTest LEqual
            Cull [_CullMode]
            Stencil
            {
                Ref [_HydroHullMaskStencilRef]
                WriteMask [_HydroHullMaskStencilWrite]
                Comp Always
                Pass Replace
            }
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            struct Attributes
            {
                float4 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                UNITY_VERTEX_OUTPUT_STEREO
            };
            Varyings Vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                return output;
            }
            half4 Frag(Varyings input) : SV_Target
            {
                return 0;
            }
            ENDHLSL
        }
    }
    FallBack Off
}
