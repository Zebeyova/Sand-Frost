Shader "Zebeyova/TrackBrush" {
    Properties {
        [HideInInspector] _MainTex ("Track History", 2D) = "black" {}
        [HideInInspector] _SegmentEnds ("Segment Ends", Vector) = (0, 0, 0, 0)
        [HideInInspector] _PatchSize ("Patch Size", Vector) = (16, 16, 0, 0)
        [HideInInspector] _TrackRadius ("Track Radius", Float) = 0.25
        _Strength ("Depression Strength", Range(0, 1)) = 0.8
        _RidgeStrength ("Ridge Strength", Range(0, 1)) = 0.5
        _EdgeSoftness ("Edge Softness", Range(0.01, 0.5)) = 0.15
    }

    SubShader {
        Tags { "RenderPipeline" = "UniversalPipeline" }

        Pass {
            Name "ContinuousTrackBrush"
            Cull Off
            ZWrite Off
            ZTest Always
            Blend Off

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma target 3.0
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            float4 _MainTex_TexelSize;

            CBUFFER_START(UnityPerMaterial)
            float4 _SegmentEnds;
            float4 _PatchSize;
            float _TrackRadius;
            float _Strength;
            float _RidgeStrength;
            float _EdgeSoftness;
            CBUFFER_END

            struct Varyings {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings Vert(float4 positionOS : POSITION, float2 uv : TEXCOORD0) {
                Varyings output;
                output.positionCS = TransformObjectToHClip(positionOS.xyz);
                output.uv = uv;
                return output;
            }

            float4 Frag(Varyings input) : SV_Target {
                float4 history = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
                // Patch UV1 maps both boundaries to texel centres. Invert that mapping here.
                float2 size = _MainTex_TexelSize.zw;
                float2 position = floor(input.uv * size) * (_PatchSize.xy / (size - 1.0));
                float2 ab = _SegmentEnds.zw - _SegmentEnds.xy;
                float2 ap = position - _SegmentEnds.xy;
                float t = saturate(dot(ap, ab) / max(dot(ab, ab), 1e-10));
                float d = length(ap - t * ab) / max(_TrackRadius, 0.0001);
                float softness = max(_EdgeSoftness, 0.01);
                if (d >= 1.0 + softness) return history;

                float edge = smoothstep(1.0 - softness, 1.0, d);
                float compression = (1.0 - edge) * _Strength;
                float ridge = edge * (1.0 - smoothstep(1.0, 1.0 + softness, d)) * _RidgeStrength * _Strength;

                // Keep the entire profile of the deepest imprint. Only compare ridge heights
                // on a tie, so a previous end cap cannot survive inside a new segment.
                // Compare at the same precision as the ARGB32 history for order-independent joins.
                float2 oldRG = round(history.rg * 255.0);
                float2 newRG = round(float2(compression, ridge) * 255.0);
                if (newRG.x < oldRG.x || (newRG.x == oldRG.x && newRG.y <= oldRG.y))
                    return history;

                return float4(compression, ridge, 0.0, max(compression, ridge));
            }
            ENDHLSL
        }
    }

    Fallback "Hidden/Universal Render Pipeline/FallbackError"
}
