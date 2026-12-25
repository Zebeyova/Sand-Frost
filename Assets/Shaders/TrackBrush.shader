Shader "Zebeyova/TrackBrush" {
    Properties {
        [HideInInspector]
        _MainTex ("Track History", 2D) = "black" {}
        [HideInInspector]
        _BrushSize ("Brush Size", Vector) =  (1, 1, 0, 0)
        [HideInInspector]
        _SegmentHalfLength ("Segment Half Length", Float) = 0
        [HideInInspector]
        _TrackRadius ("Track Radius", Float) = 0.25
        _Strength ("Depression Strength", Range(0, 1)) = 0.8
        _RidgeStrength ("Ridge Strength", Range(0, 1)) = 0.5
        _EdgeSoftness ("Edge Softness", Range(0.01, 0.5)) = 0.15
        _Smoothing ("History Smoothing", Range(0, 1)) = 0.35
    }

    SubShader {
        Tags { "RenderPipeline" = "UniversalPipeline" "Queue" = "Transparent" "RenderType" = "Transparent" }

        HLSLINCLUDE
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

        CBUFFER_START(UnityPerMaterial)
        float4 _BrushSize;
        float _SegmentHalfLength;
        float _TrackRadius;
        float _Strength;
        float _RidgeStrength;
        float _EdgeSoftness;
        float _Smoothing;
        CBUFFER_END
        ENDHLSL

        Pass {
            Name "ContinuousTrackBrush"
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
                output.uv = input.uv;
                return output;
            }

            half4 Frag(Varyings input) : SV_Target {
                // Measure distance in world-sized brush coordinates so stretching the
                // quad extends the segment without stretching its circular end caps.
                float2 position = (input.uv - 0.5) * _BrushSize.xy;
                float2 nearest = float2(0.0, clamp(position.y, -_SegmentHalfLength, _SegmentHalfLength));
                float distanceToSegment = length(position - nearest) / max(_TrackRadius, 0.0001);
                float softness = max(_EdgeSoftness, 0.01);
                float edge = smoothstep(1.0 - softness, 1.0, distanceToSegment);
                float depression = (1.0 - edge) * saturate(_Strength);
                float ridge = edge * (1.0 - smoothstep(1.0, 1.0 + softness, distanceToSegment));
                ridge *= saturate(_RidgeStrength) * saturate(_Strength);

                // R is compression, G is the surrounding ridge. The surface graph
                // suppresses G inside the accumulated R mask at turns and crossings.
                return half4(depression, ridge, 0.0, max(depression, ridge));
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

        Pass {
            Name "SmoothHistory"
            Tags { "LightMode" = "TrackHistorySmooth" }

            Blend One Zero
            Cull Off
            ZWrite Off
            ZTest Always

            HLSLPROGRAM
            #pragma vertex VertSmoothHistory
            #pragma fragment FragSmoothHistory
            #pragma target 3.0

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            float4 _MainTex_TexelSize;

            struct SmoothHistoryAttributes {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct SmoothHistoryVaryings {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            SmoothHistoryVaryings VertSmoothHistory(SmoothHistoryAttributes input) {
                SmoothHistoryVaryings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv;
                return output;
            }

            half4 FragSmoothHistory(SmoothHistoryVaryings input) : SV_Target {
                float2 texel = _MainTex_TexelSize.xy;
                half4 center = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
                half4 blur = center * 4.0h;
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(texel.x, 0.0)) * 2.0h;
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv - float2(texel.x, 0.0)) * 2.0h;
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(0.0, texel.y)) * 2.0h;
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv - float2(0.0, texel.y)) * 2.0h;
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + texel);
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv - texel);
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(texel.x, -texel.y));
                blur += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(-texel.x, texel.y));
                blur /= 16.0h;
                return lerp(center, blur, saturate(_Smoothing));
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
