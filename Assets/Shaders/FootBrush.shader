Shader "Zebeyova/FootBrush" {
    Properties {
        [HideInInspector] _MainTex ("Track History", 2D) = "black" {}
        _BrushTex ("Brush Texture", 2D) = "white" {}
        _Strength ("Depression Strength", Range(0, 1)) = 0.8
        _RidgeStrength ("Ridge Strength", Range(0, 1)) = 0.5
        _EdgeSoftness ("Edge Softness", Range(0.001, 0.5)) = 0.12
    }

    SubShader {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Transparent" "RenderType" = "Transparent" }

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        CBUFFER_START(UnityPerMaterial)
        float4 _BrushTex_ST;
        float _Strength;
        float _RidgeStrength;
        float _EdgeSoftness;
        CBUFFER_END
        ENDHLSL

        Pass {
            Name "SandFootprintBrush"
            Tags { "LightMode" = "SRPDefaultUnlit" }

            BlendOp Max
            Blend One One
            Cull Off
            ZWrite Off
            ZTest Always

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma target 3.0

            TEXTURE2D(_BrushTex);
            SAMPLER(sampler_BrushTex);

            struct Attributes {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings Vert(Attributes input) {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _BrushTex);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target {
                half4 brushSample = SAMPLE_TEXTURE2D(_BrushTex, sampler_BrushTex, input.uv);
                half textureMask = brushSample.r * brushSample.a;

                half distanceToCenter = length(input.uv - 0.5h) * 2.0h;
                half softness = max((half)_EdgeSoftness, 0.001h);
                half circleMask = 1.0h - smoothstep(1.0h - softness, 1.0h, distanceToCenter);
                half depression = textureMask * circleMask;

                half ridgeOuter = 1.0h - smoothstep(1.0h, 1.0h + softness, distanceToCenter);
                half ridgeInner = 1.0h - smoothstep(1.0h - softness * 2.0h, 1.0h, distanceToCenter);
                half ridge = saturate(ridgeOuter - ridgeInner) * textureMask;

                return half4(depression, ridge, 0.0h, 1.0h);
            }
            ENDHLSL
        }

        Pass {
            Name "AccumulateHistory"
            Tags { "LightMode" = "TrackHistoryMerge" }

            BlendOp Max
            Blend One One
            Cull Off
            ZWrite Off
            ZTest Always

            HLSLPROGRAM
            #pragma vertex VertHistory
            #pragma fragment FragHistory
            #pragma target 3.0

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            struct HistoryAttributes {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct HistoryVaryings {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            HistoryVaryings VertHistory(HistoryAttributes input) {
                HistoryVaryings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv;
                return output;
            }

            half4 FragHistory(HistoryVaryings input) : SV_Target {
                return SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
