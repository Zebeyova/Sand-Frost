// Standalone Universal Render Pipeline shader.
Shader "BK/VegetationTrunk"
{
	Properties
	{
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		[Header(Main Maps)][Space(10)]_Color("Main Color", Color) = (1,1,1,1)
		_MainTex("Albedo", 2D) = "white" {}
		_BumpMap("Normal", 2D) = "bump" {}
		_NormalPower("Normal Power", Range( 0 , 1)) = 1
		_MetallicROcclusionGSmoothnessA("Metallic (R) Occlusion (G) Smoothness (A)", 2D) = "white" {}
		_MetallicPower("Metallic Power", Range( 0 , 1)) = 0.5
		_SmoothnessPower("Smoothness Power", Range( 0 , 1)) = 0.5
		_OcclusionPower("Occlusion Power", Range( 0 , 1)) = 1
		_VertexOcclusionPower("Vertex Occlusion Power", Range( 0 , 1)) = 1
		[Space(10)][Header(Layer)][Space(10)][Toggle]_UseVertexColor("Use Vertex Color", Float) = 1
		_LayerPower("Layer Power", Range( 0 , 1)) = 0.5
		_LayerThreshold("Layer Threshold", Range( 0 , 100)) = 1
		_LayerPosition("Layer Position", Float) = 0
		_LayerContrast("Layer Contrast", Float) = 0
		[Space(10)][Header(Layer Maps)][Space(10)]_2ndColor("Color", Color) = (1,1,1,1)
		_LayerAlbedoMap("Albedo", 2D) = "white" {}
		_LayerNormalMap("Normal", 2D) = "bump" {}
		_2ndNormalPower("Normal Power", Range( 0 , 1)) = 1
		[Toggle]_BlendNormals("Blend Normals", Float) = 1
		_DetailMetallicGlossMap("Metallic (R) Occlusion (G) Smoothness (A)", 2D) = "black" {}
		_LayerMetallicPower("Layer Metallic Power", Range( 0 , 1)) = 0.5
		_LayerSmoothnessPower("Layer Smoothness Power", Range( 0 , 1)) = 0.5
		_LayerOcclusionPower("Layer Occlusion Power", Range( 0 , 1)) = 1
		[Space(10)][Header(Wind)][Space(10)]_WindMultiplier("Wind Multiplier", Float) = 0
		_WindTrunkPosition("Wind Trunk Position", Float) = 0
		_WindTrunkContrast("Wind Trunk Contrast", Float) = 10
		[HideInInspector] _texcoord( "", 2D ) = "white" {}

		[HideInInspector][ToggleOff] _SpecularHighlights("Specular Highlights", Float) = 1
		[HideInInspector][ToggleOff] _EnvironmentReflections("Environment Reflections", Float) = 1
		[HideInInspector][ToggleOff] _ReceiveShadows("Receive Shadows", Float) = 1.0

		[HideInInspector] _QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector] _QueueControl("_QueueControl", Float) = -1

        [HideInInspector][NoScaleOffset] unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}

	}

	SubShader
	{
		LOD 0

		Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" "UniversalMaterialType"="Lit" }

		Cull Back
		ZWrite On
		ZTest LEqual
		Offset 0 , 0
		AlphaToMask Off

		HLSLINCLUDE
		#pragma target 4.5
		#pragma prefer_hlslcc gles
		// ensure rendering platforms toggle list is visible

		#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
		#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Filtering.hlsl"
		ENDHLSL

		Pass
		{

			Name "Forward"
			Tags { "LightMode"="UniversalForward" }

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile _ LOD_FADE_CROSSFADE
			#pragma multi_compile_fog

			#define _NORMALMAP 1

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ EVALUATE_SH_MIXED EVALUATE_SH_VERTEX
			#pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
			#pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
			#pragma multi_compile _ _LIGHT_LAYERS
			#pragma multi_compile_fragment _ _LIGHT_COOKIES
			#pragma multi_compile _ _CLUSTER_LIGHT_LOOP

			#pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
			#pragma multi_compile _ SHADOWS_SHADOWMASK
			#pragma multi_compile _ DIRLIGHTMAP_COMBINED
			#pragma multi_compile _ LIGHTMAP_ON
			#pragma multi_compile _ DYNAMICLIGHTMAP_ON
			#pragma multi_compile _ USE_LEGACY_LIGHTMAPS
			#pragma multi_compile_fragment _ DEBUG_DISPLAY

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_FORWARD

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ProbeVolumeVariants.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#if defined(UNITY_INSTANCING_ENABLED) && defined(_TERRAIN_INSTANCED_PERPIXEL_NORMAL)
				#define ENABLE_TERRAIN_PERPIXEL_NORMAL
			#endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float4 lightmapUVOrVertexSH : TEXCOORD1;
				half4 fogFactorAndVertexLight : TEXCOORD2;
				float4 tSpace0 : TEXCOORD3;
				float4 tSpace1 : TEXCOORD4;
				float4 tSpace2 : TEXCOORD5;
				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					float4 shadowCoord : TEXCOORD6;
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
					float2 dynamicLightmapUV : TEXCOORD7;
				#endif
				#if defined(USE_APV_PROBE_OCCLUSION)
					float4 probeOcclusion : TEXCOORD8;
				#endif
				float4 effectTexcoord9 : TEXCOORD9;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
			TEXTURE2D(_LayerAlbedoMap); SAMPLER(sampler_LayerAlbedoMap);
			TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
			TEXTURE2D(_LayerNormalMap); SAMPLER(sampler_LayerNormalMap);
			TEXTURE2D(_MetallicROcclusionGSmoothnessA); SAMPLER(sampler_MetallicROcclusionGSmoothnessA);
			TEXTURE2D(_DetailMetallicGlossMap); SAMPLER(sampler_DetailMetallicGlossMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

				output.effectTexcoord9.xy = input.texcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );
				VertexNormalInputs normalInput = GetVertexNormalInputs( input.normalOS, input.tangentOS );

				output.tSpace0 = float4( normalInput.normalWS, vertexInput.positionWS.x );
				output.tSpace1 = float4( normalInput.tangentWS, vertexInput.positionWS.y );
				output.tSpace2 = float4( normalInput.bitangentWS, vertexInput.positionWS.z );

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV( input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy );
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				OUTPUT_SH4( vertexInput.positionWS, normalInput.normalWS.xyz, GetWorldSpaceNormalizeViewDir( vertexInput.positionWS ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					output.lightmapUVOrVertexSH.zw = input.texcoord.xy;
					output.lightmapUVOrVertexSH.xy = input.texcoord.xy * unity_LightmapST.xy + unity_LightmapST.zw;
				#endif

				half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );

					half fogFactor = ComputeFogFactor( vertexInput.positionCS.z );

				output.fogFactorAndVertexLight = half4(fogFactor, vertexLight);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					output.shadowCoord = GetShadowCoord( vertexInput );
				#endif

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag ( PackedVaryings input
						#ifdef _WRITE_RENDERING_LAYERS
						, out uint outRenderingLayers : SV_Target1
						#endif
						 ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float2 sampleCoords = (input.lightmapUVOrVertexSH.zw / _TerrainHeightmapRecipSize.zw + 0.5f) * _TerrainHeightmapRecipSize.xy;
					float3 WorldNormal = TransformObjectToWorldNormal(normalize(SAMPLE_TEXTURE2D(_TerrainNormalmapTexture, sampler_TerrainNormalmapTexture, sampleCoords).rgb * 2 - 1));
					float3 WorldTangent = -cross(GetObjectToWorldMatrix()._13_23_33, WorldNormal);
					float3 WorldBiTangent = cross(WorldNormal, -WorldTangent);
				#else
					float3 WorldNormal = normalize( input.tSpace0.xyz );
					float3 WorldTangent = input.tSpace1.xyz;
					float3 WorldBiTangent = input.tSpace2.xyz;
				#endif

				float3 WorldPosition = float3(input.tSpace0.w,input.tSpace1.w,input.tSpace2.w);
				float3 WorldViewDirection = _WorldSpaceCameraPos.xyz  - WorldPosition;
				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 NormalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					ShadowCoords = input.shadowCoord;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					ShadowCoords = TransformWorldToShadowCoord( WorldPosition );
				#endif

				WorldViewDirection = SafeNormalize( WorldViewDirection );

				float2 uv_MainTex = input.effectTexcoord9.xy * _MainTex_ST.xy + _MainTex_ST.zw;
				float2 uv_LayerAlbedoMap = input.effectTexcoord9.xy * _LayerAlbedoMap_ST.xy + _LayerAlbedoMap_ST.zw;
				float2 uv_BumpMap = input.effectTexcoord9.xy * _BumpMap_ST.xy + _BumpMap_ST.zw;
				float3 unpack3 = UnpackNormalScale( SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, uv_BumpMap ), _NormalPower );
				unpack3.z = lerp( 1, unpack3.z, saturate(_NormalPower) );
				float3 tex2DNode3 = unpack3;
				float2 uv_LayerNormalMap = input.effectTexcoord9.xy * _LayerNormalMap_ST.xy + _LayerNormalMap_ST.zw;
				float3 unpack137 = UnpackNormalScale( SAMPLE_TEXTURE2D(_LayerNormalMap, sampler_LayerNormalMap, uv_LayerNormalMap ), _2ndNormalPower );
				unpack137.z = lerp( 1, unpack137.z, saturate(_2ndNormalPower) );
				float3 tex2DNode137 = unpack137;
				float3 tanToWorld0 = float3( WorldTangent.x, WorldBiTangent.x, WorldNormal.x );
				float3 tanToWorld1 = float3( WorldTangent.y, WorldBiTangent.y, WorldNormal.y );
				float3 tanToWorld2 = float3( WorldTangent.z, WorldBiTangent.z, WorldNormal.z );
				float3 tanNormal14 = tex2DNode137;
				float3 worldNormal14 = float3(dot(tanToWorld0,tanNormal14), dot(tanToWorld1,tanNormal14), dot(tanToWorld2,tanNormal14));
				float4 temp_cast_0 = (worldNormal14.y).xxxx;
				float DepositLayerColor205 = input.effectColor.b;
				float saferPower109 = abs( DepositLayerColor205 );
				float4 temp_cast_1 = (pow( saferPower109 , _LayerPosition )).xxxx;
				float4 clampResult105 = clamp( CalculateContrast(_LayerContrast,temp_cast_1) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 temp_cast_2 = (( 1.0 - _LayerPower )).xxxx;
				float4 saferPower24 = abs( saturate( ( ( ( 1.0 - tex2DNode3.g ) * (( _UseVertexColor )?( ( pow( clampResult105 , temp_cast_2 ) * clampResult105 ) ):( temp_cast_0 )) ) + _LayerPower ) ) );
				float4 temp_cast_3 = (_LayerThreshold).xxxx;
				float4 BlendAlpha85 = pow( saferPower24 , temp_cast_3 );
				float4 lerpResult26 = lerp( ( _Color * SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv_MainTex ) ) , ( _2ndColor * SAMPLE_TEXTURE2D(_LayerAlbedoMap, sampler_LayerAlbedoMap, uv_LayerAlbedoMap ) ) , BlendAlpha85);
				float4 Albedo187 = lerpResult26;

				float3 lerpResult13 = lerp( tex2DNode3 , tex2DNode137 , BlendAlpha85.rgb);
				float4 color81 = IsGammaSpace() ? float4(0.01176471,0,1,1) : float4(0.0009105813,0,1,1);
				float4 lerpResult78 = lerp( color81 , float4( tex2DNode137 , 0.0 ) , BlendAlpha85);
				float3 Normals184 = (( _BlendNormals )?( BlendNormal( tex2DNode3 , lerpResult78.rgb ) ):( lerpResult13 ));

				float2 uv_MetallicROcclusionGSmoothnessA = input.effectTexcoord9.xy * _MetallicROcclusionGSmoothnessA_ST.xy + _MetallicROcclusionGSmoothnessA_ST.zw;
				float4 tex2DNode7 = SAMPLE_TEXTURE2D(_MetallicROcclusionGSmoothnessA, sampler_MetallicROcclusionGSmoothnessA, uv_MetallicROcclusionGSmoothnessA );
				float2 uv_DetailMetallicGlossMap = input.effectTexcoord9.xy * _DetailMetallicGlossMap_ST.xy + _DetailMetallicGlossMap_ST.zw;
				float4 tex2DNode139 = SAMPLE_TEXTURE2D(_DetailMetallicGlossMap, sampler_DetailMetallicGlossMap, uv_DetailMetallicGlossMap );
				float lerpResult30 = lerp( ( tex2DNode7.r * _MetallicPower ) , ( tex2DNode139.r * _LayerMetallicPower ) , BlendAlpha85.r);
				float Metallic192 = lerpResult30;

				float lerpResult31 = lerp( ( tex2DNode7.a * _SmoothnessPower ) , ( tex2DNode139.a * _LayerSmoothnessPower ) , BlendAlpha85.r);
				float Smoothness193 = lerpResult31;

				float saferPower220 = abs( tex2DNode7.g );
				float temp_output_220_0 = pow( saferPower220 , _OcclusionPower );
				float saferPower221 = abs( tex2DNode139.g );
				float lerpResult33 = lerp( temp_output_220_0 , ( temp_output_220_0 * pow( saferPower221 , _LayerOcclusionPower ) ) , BlendAlpha85.r);
				float saferPower244 = abs( input.effectColor.a );
				float clampResult253 = clamp( pow( saferPower244 , _VertexOcclusionPower ) , 0.5 , 1.0 );
				float Occlusion191 = ( lerpResult33 * clampResult253 );

				float3 BaseColor = Albedo187.rgb;
				float3 Normal = Normals184;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = Metallic192;
				float Smoothness = Smoothness193;
				float Occlusion = Occlusion191;
				float Alpha = 1;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;
				float3 BakedGI = 0;
				float3 RefractionColor = 1;
				float RefractionIndex = 1;
				float3 Transmission = 1;
				float3 Translucency = 1;

				#ifdef _CLEARCOAT
					float CoatMask = 0;
					float CoatSmoothness = 0;
				#endif

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				InputData inputData = (InputData)0;
				inputData.positionWS = WorldPosition;
				inputData.positionCS = input.positionCS;
				inputData.viewDirectionWS = WorldViewDirection;

				#ifdef _NORMALMAP
						#if _NORMAL_DROPOFF_TS
							inputData.normalWS = TransformTangentToWorld(Normal, half3x3(WorldTangent, WorldBiTangent, WorldNormal));
						#elif _NORMAL_DROPOFF_OS
							inputData.normalWS = TransformObjectToWorldNormal(Normal);
						#elif _NORMAL_DROPOFF_WS
							inputData.normalWS = Normal;
						#endif
					inputData.normalWS = NormalizeNormalPerPixel(inputData.normalWS);
				#else
					inputData.normalWS = WorldNormal;
				#endif

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					inputData.shadowCoord = ShadowCoords;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					inputData.shadowCoord = TransformWorldToShadowCoord(inputData.positionWS);
				#else
					inputData.shadowCoord = float4(0, 0, 0, 0);
				#endif

					inputData.fogCoord = input.fogFactorAndVertexLight.x;
					inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float3 SH = SampleSH(inputData.normalWS.xyz);
				#else
					float3 SH = input.lightmapUVOrVertexSH.xyz;
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, input.dynamicLightmapUV.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#elif !defined(LIGHTMAP_ON) && (defined(PROBE_VOLUMES_L1) || defined(PROBE_VOLUMES_L2))
					inputData.bakedGI = SAMPLE_GI( SH, GetAbsolutePositionWS(inputData.positionWS),
						inputData.normalWS,
						inputData.viewDirectionWS,
						input.positionCS.xy,
						input.probeOcclusion,
						inputData.shadowMask );
				#else
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#endif

				inputData.normalizedScreenSpaceUV = NormalizedScreenSpaceUV;

				#if defined(DEBUG_DISPLAY)
					#if defined(DYNAMICLIGHTMAP_ON)
						inputData.dynamicLightmapUV = input.dynamicLightmapUV.xy;
					#endif
					#if defined(LIGHTMAP_ON)
						inputData.staticLightmapUV = input.lightmapUVOrVertexSH.xy;
					#else
						inputData.vertexSH = SH;
					#endif
				#endif

				SurfaceData surfaceData;
				surfaceData.albedo              = BaseColor;
				surfaceData.metallic            = saturate(Metallic);
				surfaceData.specular            = Specular;
				surfaceData.smoothness          = saturate(Smoothness),
				surfaceData.occlusion           = Occlusion,
				surfaceData.emission            = Emission,
				surfaceData.alpha               = saturate(Alpha);
				surfaceData.normalTS            = Normal;
				surfaceData.clearCoatMask       = 0;
				surfaceData.clearCoatSmoothness = 1;

				#ifdef _CLEARCOAT
					surfaceData.clearCoatMask       = saturate(CoatMask);
					surfaceData.clearCoatSmoothness = saturate(CoatSmoothness);
				#endif

				#ifdef _DBUFFER
					ApplyDecalToSurfaceData(input.positionCS, surfaceData, inputData);
				#endif

					half4 color = UniversalFragmentPBR( inputData, surfaceData);

					#ifdef TERRAIN_SPLAT_ADDPASS
						color.rgb = MixFogColor(color.rgb, half3( 0, 0, 0 ), input.fogFactorAndVertexLight.x );
					#else
						color.rgb = MixFog(color.rgb, input.fogFactorAndVertexLight.x);
					#endif

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif

				return color;
			}

			ENDHLSL
		}

		Pass
		{

			Name "ShadowCaster"
			Tags { "LightMode"="ShadowCaster" }

			ZWrite On
			ZTest LEqual
			AlphaToMask Off
			ColorMask 0

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _NORMALMAP 1

			#pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_SHADOWCASTER

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			float3 _LightDirection;
			float3 _LightPosition;

			PackedVaryings VertexFunction( Attributes input )
			{
				PackedVaryings output;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;
					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				float3 normalWS = TransformObjectToWorldDir(input.normalOS);

				#if _CASTING_PUNCTUAL_LIGHT_SHADOW
					float3 lightDirectionWS = normalize(_LightPosition - positionWS);
				#else
					float3 lightDirectionWS = _LightDirection;
				#endif

				float4 positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, lightDirectionWS));

				#if UNITY_REVERSED_Z
					positionCS.z = min(positionCS.z, positionCS.w * UNITY_NEAR_CLIP_VALUE);
				#else
					positionCS.z = max(positionCS.z, positionCS.w * UNITY_NEAR_CLIP_VALUE);
				#endif

				output.positionCS = positionCS;
				output.clipPosV = positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input
						 ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float Alpha = 1;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;

				#ifdef _ALPHATEST_ON
					#ifdef _ALPHATEST_SHADOW_ON
						clip(Alpha - AlphaClipThresholdShadow);
					#else
						clip(Alpha - AlphaClipThreshold);
					#endif
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				return 0;
			}
			ENDHLSL
		}

		Pass
		{

			Name "DepthOnly"
			Tags { "LightMode"="DepthOnly" }

			ZWrite On
			ColorMask R
			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input
						 ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float Alpha = 1;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				return 0;
			}
			ENDHLSL
		}

		Pass
		{

			Name "Meta"
			Tags { "LightMode"="Meta" }

			Cull Off

			HLSLPROGRAM
			#define _NORMAL_DROPOFF_TS 1

			#define _NORMALMAP 1

			#pragma shader_feature EDITOR_VISUALIZATION

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_META

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MetaInput.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 texcoord0 : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				#ifdef EDITOR_VISUALIZATION
					float4 VizUV : TEXCOORD2;
					float4 LightCoord : TEXCOORD3;
				#endif
				float4 effectTexcoord4 : TEXCOORD4;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectTexcoord6 : TEXCOORD6;
				float4 effectTexcoord7 : TEXCOORD7;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
			TEXTURE2D(_LayerAlbedoMap); SAMPLER(sampler_LayerAlbedoMap);
			TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
			TEXTURE2D(_LayerNormalMap); SAMPLER(sampler_LayerNormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

				float3 effectWorldTangent = TransformObjectToWorldDir(input.effectTangent.xyz);
				output.effectTexcoord5.xyz = effectWorldTangent;
				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				output.effectTexcoord6.xyz = effectWorldNormal;
				float effectVertexTangentSign = input.effectTangent.w * ( unity_WorldTransformParams.w >= 0.0 ? 1.0 : -1.0 );
				float3 effectWorldBitangent = cross( effectWorldNormal, effectWorldTangent ) * effectVertexTangentSign;
				output.effectTexcoord7.xyz = effectWorldBitangent;

				output.effectTexcoord4.xy = input.texcoord0.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord4.zw = 0;
				output.effectTexcoord5.w = 0;
				output.effectTexcoord6.w = 0;
				output.effectTexcoord7.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				output.positionCS = MetaVertexPosition( input.positionOS, input.texcoord1.xy, input.texcoord1.xy, unity_LightmapST, unity_DynamicLightmapST );

				#ifdef EDITOR_VISUALIZATION
					float2 VizUV = 0;
					float4 LightCoord = 0;
					UnityEditorVizData(input.positionOS.xyz, input.texcoord0.xy, input.texcoord1.xy, input.texcoord2.xy, VizUV, LightCoord);
					output.VizUV = float4(VizUV, 0, 0);
					output.LightCoord = LightCoord;
				#endif

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input  ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float2 uv_MainTex = input.effectTexcoord4.xy * _MainTex_ST.xy + _MainTex_ST.zw;
				float2 uv_LayerAlbedoMap = input.effectTexcoord4.xy * _LayerAlbedoMap_ST.xy + _LayerAlbedoMap_ST.zw;
				float2 uv_BumpMap = input.effectTexcoord4.xy * _BumpMap_ST.xy + _BumpMap_ST.zw;
				float3 unpack3 = UnpackNormalScale( SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, uv_BumpMap ), _NormalPower );
				unpack3.z = lerp( 1, unpack3.z, saturate(_NormalPower) );
				float3 tex2DNode3 = unpack3;
				float2 uv_LayerNormalMap = input.effectTexcoord4.xy * _LayerNormalMap_ST.xy + _LayerNormalMap_ST.zw;
				float3 unpack137 = UnpackNormalScale( SAMPLE_TEXTURE2D(_LayerNormalMap, sampler_LayerNormalMap, uv_LayerNormalMap ), _2ndNormalPower );
				unpack137.z = lerp( 1, unpack137.z, saturate(_2ndNormalPower) );
				float3 tex2DNode137 = unpack137;
				float3 effectWorldTangent = input.effectTexcoord5.xyz;
				float3 effectWorldNormal = input.effectTexcoord6.xyz;
				float3 effectWorldBitangent = input.effectTexcoord7.xyz;
				float3 tanToWorld0 = float3( effectWorldTangent.x, effectWorldBitangent.x, effectWorldNormal.x );
				float3 tanToWorld1 = float3( effectWorldTangent.y, effectWorldBitangent.y, effectWorldNormal.y );
				float3 tanToWorld2 = float3( effectWorldTangent.z, effectWorldBitangent.z, effectWorldNormal.z );
				float3 tanNormal14 = tex2DNode137;
				float3 worldNormal14 = float3(dot(tanToWorld0,tanNormal14), dot(tanToWorld1,tanNormal14), dot(tanToWorld2,tanNormal14));
				float4 temp_cast_0 = (worldNormal14.y).xxxx;
				float DepositLayerColor205 = input.effectColor.b;
				float saferPower109 = abs( DepositLayerColor205 );
				float4 temp_cast_1 = (pow( saferPower109 , _LayerPosition )).xxxx;
				float4 clampResult105 = clamp( CalculateContrast(_LayerContrast,temp_cast_1) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 temp_cast_2 = (( 1.0 - _LayerPower )).xxxx;
				float4 saferPower24 = abs( saturate( ( ( ( 1.0 - tex2DNode3.g ) * (( _UseVertexColor )?( ( pow( clampResult105 , temp_cast_2 ) * clampResult105 ) ):( temp_cast_0 )) ) + _LayerPower ) ) );
				float4 temp_cast_3 = (_LayerThreshold).xxxx;
				float4 BlendAlpha85 = pow( saferPower24 , temp_cast_3 );
				float4 lerpResult26 = lerp( ( _Color * SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv_MainTex ) ) , ( _2ndColor * SAMPLE_TEXTURE2D(_LayerAlbedoMap, sampler_LayerAlbedoMap, uv_LayerAlbedoMap ) ) , BlendAlpha85);
				float4 Albedo187 = lerpResult26;

				float3 BaseColor = Albedo187.rgb;
				float3 Emission = 0;
				float Alpha = 1;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				MetaInput metaInput = (MetaInput)0;
				metaInput.Albedo = BaseColor;
				metaInput.Emission = Emission;
				#ifdef EDITOR_VISUALIZATION
					metaInput.VizUV = input.VizUV.xy;
					metaInput.LightCoord = input.LightCoord;
				#endif

				return UnityMetaFragment(metaInput);
			}
			ENDHLSL
		}

		Pass
		{

			Name "Universal2D"
			Tags { "LightMode"="Universal2D" }

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_2D

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				float4 effectTexcoord4 : TEXCOORD4;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
			TEXTURE2D(_LayerAlbedoMap); SAMPLER(sampler_LayerAlbedoMap);
			TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
			TEXTURE2D(_LayerNormalMap); SAMPLER(sampler_LayerNormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_TRANSFER_INSTANCE_ID( input, output );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

				float3 effectWorldTangent = TransformObjectToWorldDir(input.effectTangent.xyz);
				output.effectTexcoord3.xyz = effectWorldTangent;
				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				output.effectTexcoord4.xyz = effectWorldNormal;
				float effectVertexTangentSign = input.effectTangent.w * ( unity_WorldTransformParams.w >= 0.0 ? 1.0 : -1.0 );
				float3 effectWorldBitangent = cross( effectWorldNormal, effectWorldTangent ) * effectVertexTangentSign;
				output.effectTexcoord5.xyz = effectWorldBitangent;

				output.effectTexcoord2.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;
				output.effectTexcoord3.w = 0;
				output.effectTexcoord4.w = 0;
				output.effectTexcoord5.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input  ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float2 uv_MainTex = input.effectTexcoord2.xy * _MainTex_ST.xy + _MainTex_ST.zw;
				float2 uv_LayerAlbedoMap = input.effectTexcoord2.xy * _LayerAlbedoMap_ST.xy + _LayerAlbedoMap_ST.zw;
				float2 uv_BumpMap = input.effectTexcoord2.xy * _BumpMap_ST.xy + _BumpMap_ST.zw;
				float3 unpack3 = UnpackNormalScale( SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, uv_BumpMap ), _NormalPower );
				unpack3.z = lerp( 1, unpack3.z, saturate(_NormalPower) );
				float3 tex2DNode3 = unpack3;
				float2 uv_LayerNormalMap = input.effectTexcoord2.xy * _LayerNormalMap_ST.xy + _LayerNormalMap_ST.zw;
				float3 unpack137 = UnpackNormalScale( SAMPLE_TEXTURE2D(_LayerNormalMap, sampler_LayerNormalMap, uv_LayerNormalMap ), _2ndNormalPower );
				unpack137.z = lerp( 1, unpack137.z, saturate(_2ndNormalPower) );
				float3 tex2DNode137 = unpack137;
				float3 effectWorldTangent = input.effectTexcoord3.xyz;
				float3 effectWorldNormal = input.effectTexcoord4.xyz;
				float3 effectWorldBitangent = input.effectTexcoord5.xyz;
				float3 tanToWorld0 = float3( effectWorldTangent.x, effectWorldBitangent.x, effectWorldNormal.x );
				float3 tanToWorld1 = float3( effectWorldTangent.y, effectWorldBitangent.y, effectWorldNormal.y );
				float3 tanToWorld2 = float3( effectWorldTangent.z, effectWorldBitangent.z, effectWorldNormal.z );
				float3 tanNormal14 = tex2DNode137;
				float3 worldNormal14 = float3(dot(tanToWorld0,tanNormal14), dot(tanToWorld1,tanNormal14), dot(tanToWorld2,tanNormal14));
				float4 temp_cast_0 = (worldNormal14.y).xxxx;
				float DepositLayerColor205 = input.effectColor.b;
				float saferPower109 = abs( DepositLayerColor205 );
				float4 temp_cast_1 = (pow( saferPower109 , _LayerPosition )).xxxx;
				float4 clampResult105 = clamp( CalculateContrast(_LayerContrast,temp_cast_1) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 temp_cast_2 = (( 1.0 - _LayerPower )).xxxx;
				float4 saferPower24 = abs( saturate( ( ( ( 1.0 - tex2DNode3.g ) * (( _UseVertexColor )?( ( pow( clampResult105 , temp_cast_2 ) * clampResult105 ) ):( temp_cast_0 )) ) + _LayerPower ) ) );
				float4 temp_cast_3 = (_LayerThreshold).xxxx;
				float4 BlendAlpha85 = pow( saferPower24 , temp_cast_3 );
				float4 lerpResult26 = lerp( ( _Color * SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv_MainTex ) ) , ( _2ndColor * SAMPLE_TEXTURE2D(_LayerAlbedoMap, sampler_LayerAlbedoMap, uv_LayerAlbedoMap ) ) , BlendAlpha85);
				float4 Albedo187 = lerpResult26;

				float3 BaseColor = Albedo187.rgb;
				float Alpha = 1;
				float AlphaClipThreshold = 0.5;

				half4 color = half4(BaseColor, Alpha );

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				return color;
			}
			ENDHLSL
		}

		Pass
		{

			Name "DepthNormals"
			Tags { "LightMode"="DepthNormals" }

			ZWrite On
			Blend One Zero
			ZTest LEqual
			ZWrite On

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_DEPTHNORMALSONLY
			//#define SHADERPASS SHADERPASS_DEPTHNORMALS

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 worldNormal : TEXCOORD1;
				float4 worldTangent : TEXCOORD2;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectTexcoord6 : TEXCOORD6;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
			TEXTURE2D(_LayerNormalMap); SAMPLER(sampler_LayerNormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				float3 effectWorldTangent = TransformObjectToWorldDir(input.tangentOS.xyz);
				float effectVertexTangentSign = input.tangentOS.w * ( unity_WorldTransformParams.w >= 0.0 ? 1.0 : -1.0 );
				float3 effectWorldBitangent = cross( effectWorldNormal, effectWorldTangent ) * effectVertexTangentSign;
				output.effectTexcoord6.xyz = effectWorldBitangent;

				output.effectTexcoord5.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.zw = 0;
				output.effectTexcoord6.w = 0;
					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				float3 normalWS = TransformObjectToWorldNormal( input.normalOS );
				float4 tangentWS = float4( TransformObjectToWorldDir( input.tangentOS.xyz ), input.tangentOS.w );

				output.worldNormal = normalWS;
				output.worldTangent = tangentWS;

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			void frag(	PackedVaryings input
						, out half4 outNormalWS : SV_Target0
						#ifdef _WRITE_RENDERING_LAYERS
						, out uint outRenderingLayers : SV_Target1
						#endif
						 )
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float3 WorldNormal = input.worldNormal;
				float4 WorldTangent = input.worldTangent;

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_BumpMap = input.effectTexcoord5.xy * _BumpMap_ST.xy + _BumpMap_ST.zw;
				float3 unpack3 = UnpackNormalScale( SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, uv_BumpMap ), _NormalPower );
				unpack3.z = lerp( 1, unpack3.z, saturate(_NormalPower) );
				float3 tex2DNode3 = unpack3;
				float2 uv_LayerNormalMap = input.effectTexcoord5.xy * _LayerNormalMap_ST.xy + _LayerNormalMap_ST.zw;
				float3 unpack137 = UnpackNormalScale( SAMPLE_TEXTURE2D(_LayerNormalMap, sampler_LayerNormalMap, uv_LayerNormalMap ), _2ndNormalPower );
				unpack137.z = lerp( 1, unpack137.z, saturate(_2ndNormalPower) );
				float3 tex2DNode137 = unpack137;
				float3 effectWorldBitangent = input.effectTexcoord6.xyz;
				float3 tanToWorld0 = float3( WorldTangent.xyz.x, effectWorldBitangent.x, WorldNormal.x );
				float3 tanToWorld1 = float3( WorldTangent.xyz.y, effectWorldBitangent.y, WorldNormal.y );
				float3 tanToWorld2 = float3( WorldTangent.xyz.z, effectWorldBitangent.z, WorldNormal.z );
				float3 tanNormal14 = tex2DNode137;
				float3 worldNormal14 = float3(dot(tanToWorld0,tanNormal14), dot(tanToWorld1,tanNormal14), dot(tanToWorld2,tanNormal14));
				float4 temp_cast_0 = (worldNormal14.y).xxxx;
				float DepositLayerColor205 = input.effectColor.b;
				float saferPower109 = abs( DepositLayerColor205 );
				float4 temp_cast_1 = (pow( saferPower109 , _LayerPosition )).xxxx;
				float4 clampResult105 = clamp( CalculateContrast(_LayerContrast,temp_cast_1) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 temp_cast_2 = (( 1.0 - _LayerPower )).xxxx;
				float4 saferPower24 = abs( saturate( ( ( ( 1.0 - tex2DNode3.g ) * (( _UseVertexColor )?( ( pow( clampResult105 , temp_cast_2 ) * clampResult105 ) ):( temp_cast_0 )) ) + _LayerPower ) ) );
				float4 temp_cast_3 = (_LayerThreshold).xxxx;
				float4 BlendAlpha85 = pow( saferPower24 , temp_cast_3 );
				float3 lerpResult13 = lerp( tex2DNode3 , tex2DNode137 , BlendAlpha85.rgb);
				float4 color81 = IsGammaSpace() ? float4(0.01176471,0,1,1) : float4(0.0009105813,0,1,1);
				float4 lerpResult78 = lerp( color81 , float4( tex2DNode137 , 0.0 ) , BlendAlpha85);
				float3 Normals184 = (( _BlendNormals )?( BlendNormal( tex2DNode3 , lerpResult78.rgb ) ):( lerpResult13 ));

				float3 Normal = Normals184;
				float Alpha = 1;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(_GBUFFER_NORMALS_OCT)
					float2 octNormalWS = PackNormalOctQuadEncode(WorldNormal);
					float2 remappedOctNormalWS = saturate(octNormalWS * 0.5 + 0.5);
					half3 packedNormalWS = PackFloat2To888(remappedOctNormalWS);
					outNormalWS = half4(packedNormalWS, 0.0);
				#else
					#if defined(_NORMALMAP)
						#if _NORMAL_DROPOFF_TS
							float crossSign = (WorldTangent.w > 0.0 ? 1.0 : -1.0) * GetOddNegativeScale();
							float3 bitangent = crossSign * cross(WorldNormal.xyz, WorldTangent.xyz);
							float3 normalWS = TransformTangentToWorld(Normal, half3x3(WorldTangent.xyz, bitangent, WorldNormal.xyz));
						#elif _NORMAL_DROPOFF_OS
							float3 normalWS = TransformObjectToWorldNormal(Normal);
						#elif _NORMAL_DROPOFF_WS
							float3 normalWS = Normal;
						#endif
					#else
						float3 normalWS = WorldNormal;
					#endif
					outNormalWS = half4(NormalizeNormalPerPixel(normalWS), 0.0);
				#endif

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif
			}
			ENDHLSL
		}

		Pass
		{

			Name "GBuffer"
			Tags { "LightMode"="UniversalGBuffer" }

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile _ LOD_FADE_CROSSFADE
			#pragma multi_compile_fog

			#define _NORMALMAP 1

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
			#pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
			#pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
			#pragma multi_compile_fragment _ _RENDER_PASS_ENABLED

			#pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
			#pragma multi_compile _ _MIXED_LIGHTING_SUBTRACTIVE
			#pragma multi_compile _ SHADOWS_SHADOWMASK
			#pragma multi_compile _ DIRLIGHTMAP_COMBINED
			#pragma multi_compile _ USE_LEGACY_LIGHTMAPS
			#pragma multi_compile _ LIGHTMAP_ON
			#pragma multi_compile _ DYNAMICLIGHTMAP_ON
			#pragma multi_compile_fragment _ DEBUG_DISPLAY

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_GBUFFER

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ProbeVolumeVariants.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#if defined(UNITY_INSTANCING_ENABLED) && defined(_TERRAIN_INSTANCED_PERPIXEL_NORMAL)
				#define ENABLE_TERRAIN_PERPIXEL_NORMAL
			#endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float4 lightmapUVOrVertexSH : TEXCOORD1;
				half4 fogFactorAndVertexLight : TEXCOORD2;
				float4 tSpace0 : TEXCOORD3;
				float4 tSpace1 : TEXCOORD4;
				float4 tSpace2 : TEXCOORD5;
				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
				float4 shadowCoord : TEXCOORD6;
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
				float2 dynamicLightmapUV : TEXCOORD7;
				#endif
				#if defined(USE_APV_PROBE_OCCLUSION)
					float4 probeOcclusion : TEXCOORD8;
				#endif
				float4 effectTexcoord9 : TEXCOORD9;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
			TEXTURE2D(_LayerAlbedoMap); SAMPLER(sampler_LayerAlbedoMap);
			TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
			TEXTURE2D(_LayerNormalMap); SAMPLER(sampler_LayerNormalMap);
			TEXTURE2D(_MetallicROcclusionGSmoothnessA); SAMPLER(sampler_MetallicROcclusionGSmoothnessA);
			TEXTURE2D(_DetailMetallicGlossMap); SAMPLER(sampler_DetailMetallicGlossMap);

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/GBufferOutput.hlsl"

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

				output.effectTexcoord9.xy = input.texcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.zw = 0;
					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );
				VertexNormalInputs normalInput = GetVertexNormalInputs( input.normalOS, input.tangentOS );

				output.tSpace0 = float4( normalInput.normalWS, vertexInput.positionWS.x);
				output.tSpace1 = float4( normalInput.tangentWS, vertexInput.positionWS.y);
				output.tSpace2 = float4( normalInput.bitangentWS, vertexInput.positionWS.z);

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV(input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy);
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				OUTPUT_SH4( vertexInput.positionWS, normalInput.normalWS.xyz, GetWorldSpaceNormalizeViewDir( vertexInput.positionWS ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					output.lightmapUVOrVertexSH.zw = input.texcoord.xy;
					output.lightmapUVOrVertexSH.xy = input.texcoord.xy * unity_LightmapST.xy + unity_LightmapST.zw;
				#endif

				half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );

				output.fogFactorAndVertexLight = half4(0, vertexLight);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					output.shadowCoord = GetShadowCoord( vertexInput );
				#endif

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			GBufferFragOutput frag ( PackedVaryings input
								 )
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float2 sampleCoords = (input.lightmapUVOrVertexSH.zw / _TerrainHeightmapRecipSize.zw + 0.5f) * _TerrainHeightmapRecipSize.xy;
					float3 WorldNormal = TransformObjectToWorldNormal(normalize(SAMPLE_TEXTURE2D(_TerrainNormalmapTexture, sampler_TerrainNormalmapTexture, sampleCoords).rgb * 2 - 1));
					float3 WorldTangent = -cross(GetObjectToWorldMatrix()._13_23_33, WorldNormal);
					float3 WorldBiTangent = cross(WorldNormal, -WorldTangent);
				#else
					float3 WorldNormal = normalize( input.tSpace0.xyz );
					float3 WorldTangent = input.tSpace1.xyz;
					float3 WorldBiTangent = input.tSpace2.xyz;
				#endif

				float3 WorldPosition = float3(input.tSpace0.w,input.tSpace1.w,input.tSpace2.w);
				float3 WorldViewDirection = _WorldSpaceCameraPos.xyz  - WorldPosition;
				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 NormalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					ShadowCoords = input.shadowCoord;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					ShadowCoords = TransformWorldToShadowCoord( WorldPosition );
				#else
					ShadowCoords = float4(0, 0, 0, 0);
				#endif

				WorldViewDirection = SafeNormalize( WorldViewDirection );

				float2 uv_MainTex = input.effectTexcoord9.xy * _MainTex_ST.xy + _MainTex_ST.zw;
				float2 uv_LayerAlbedoMap = input.effectTexcoord9.xy * _LayerAlbedoMap_ST.xy + _LayerAlbedoMap_ST.zw;
				float2 uv_BumpMap = input.effectTexcoord9.xy * _BumpMap_ST.xy + _BumpMap_ST.zw;
				float3 unpack3 = UnpackNormalScale( SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, uv_BumpMap ), _NormalPower );
				unpack3.z = lerp( 1, unpack3.z, saturate(_NormalPower) );
				float3 tex2DNode3 = unpack3;
				float2 uv_LayerNormalMap = input.effectTexcoord9.xy * _LayerNormalMap_ST.xy + _LayerNormalMap_ST.zw;
				float3 unpack137 = UnpackNormalScale( SAMPLE_TEXTURE2D(_LayerNormalMap, sampler_LayerNormalMap, uv_LayerNormalMap ), _2ndNormalPower );
				unpack137.z = lerp( 1, unpack137.z, saturate(_2ndNormalPower) );
				float3 tex2DNode137 = unpack137;
				float3 tanToWorld0 = float3( WorldTangent.x, WorldBiTangent.x, WorldNormal.x );
				float3 tanToWorld1 = float3( WorldTangent.y, WorldBiTangent.y, WorldNormal.y );
				float3 tanToWorld2 = float3( WorldTangent.z, WorldBiTangent.z, WorldNormal.z );
				float3 tanNormal14 = tex2DNode137;
				float3 worldNormal14 = float3(dot(tanToWorld0,tanNormal14), dot(tanToWorld1,tanNormal14), dot(tanToWorld2,tanNormal14));
				float4 temp_cast_0 = (worldNormal14.y).xxxx;
				float DepositLayerColor205 = input.effectColor.b;
				float saferPower109 = abs( DepositLayerColor205 );
				float4 temp_cast_1 = (pow( saferPower109 , _LayerPosition )).xxxx;
				float4 clampResult105 = clamp( CalculateContrast(_LayerContrast,temp_cast_1) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 temp_cast_2 = (( 1.0 - _LayerPower )).xxxx;
				float4 saferPower24 = abs( saturate( ( ( ( 1.0 - tex2DNode3.g ) * (( _UseVertexColor )?( ( pow( clampResult105 , temp_cast_2 ) * clampResult105 ) ):( temp_cast_0 )) ) + _LayerPower ) ) );
				float4 temp_cast_3 = (_LayerThreshold).xxxx;
				float4 BlendAlpha85 = pow( saferPower24 , temp_cast_3 );
				float4 lerpResult26 = lerp( ( _Color * SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv_MainTex ) ) , ( _2ndColor * SAMPLE_TEXTURE2D(_LayerAlbedoMap, sampler_LayerAlbedoMap, uv_LayerAlbedoMap ) ) , BlendAlpha85);
				float4 Albedo187 = lerpResult26;

				float3 lerpResult13 = lerp( tex2DNode3 , tex2DNode137 , BlendAlpha85.rgb);
				float4 color81 = IsGammaSpace() ? float4(0.01176471,0,1,1) : float4(0.0009105813,0,1,1);
				float4 lerpResult78 = lerp( color81 , float4( tex2DNode137 , 0.0 ) , BlendAlpha85);
				float3 Normals184 = (( _BlendNormals )?( BlendNormal( tex2DNode3 , lerpResult78.rgb ) ):( lerpResult13 ));

				float2 uv_MetallicROcclusionGSmoothnessA = input.effectTexcoord9.xy * _MetallicROcclusionGSmoothnessA_ST.xy + _MetallicROcclusionGSmoothnessA_ST.zw;
				float4 tex2DNode7 = SAMPLE_TEXTURE2D(_MetallicROcclusionGSmoothnessA, sampler_MetallicROcclusionGSmoothnessA, uv_MetallicROcclusionGSmoothnessA );
				float2 uv_DetailMetallicGlossMap = input.effectTexcoord9.xy * _DetailMetallicGlossMap_ST.xy + _DetailMetallicGlossMap_ST.zw;
				float4 tex2DNode139 = SAMPLE_TEXTURE2D(_DetailMetallicGlossMap, sampler_DetailMetallicGlossMap, uv_DetailMetallicGlossMap );
				float lerpResult30 = lerp( ( tex2DNode7.r * _MetallicPower ) , ( tex2DNode139.r * _LayerMetallicPower ) , BlendAlpha85.r);
				float Metallic192 = lerpResult30;

				float lerpResult31 = lerp( ( tex2DNode7.a * _SmoothnessPower ) , ( tex2DNode139.a * _LayerSmoothnessPower ) , BlendAlpha85.r);
				float Smoothness193 = lerpResult31;

				float saferPower220 = abs( tex2DNode7.g );
				float temp_output_220_0 = pow( saferPower220 , _OcclusionPower );
				float saferPower221 = abs( tex2DNode139.g );
				float lerpResult33 = lerp( temp_output_220_0 , ( temp_output_220_0 * pow( saferPower221 , _LayerOcclusionPower ) ) , BlendAlpha85.r);
				float saferPower244 = abs( input.effectColor.a );
				float clampResult253 = clamp( pow( saferPower244 , _VertexOcclusionPower ) , 0.5 , 1.0 );
				float Occlusion191 = ( lerpResult33 * clampResult253 );

				float3 BaseColor = Albedo187.rgb;
				float3 Normal = Normals184;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = Metallic192;
				float Smoothness = Smoothness193;
				float Occlusion = Occlusion191;
				float Alpha = 1;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;
				float3 BakedGI = 0;
				float3 RefractionColor = 1;
				float RefractionIndex = 1;
				float3 Transmission = 1;
				float3 Translucency = 1;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				InputData inputData = (InputData)0;
				inputData.positionWS = WorldPosition;
				inputData.positionCS = input.positionCS;
				inputData.shadowCoord = ShadowCoords;

				#ifdef _NORMALMAP
					#if _NORMAL_DROPOFF_TS
						inputData.normalWS = TransformTangentToWorld(Normal, half3x3( WorldTangent, WorldBiTangent, WorldNormal ));
					#elif _NORMAL_DROPOFF_OS
						inputData.normalWS = TransformObjectToWorldNormal(Normal);
					#elif _NORMAL_DROPOFF_WS
						inputData.normalWS = Normal;
					#endif
				#else
					inputData.normalWS = WorldNormal;
				#endif

				inputData.normalWS = NormalizeNormalPerPixel(inputData.normalWS);
				inputData.viewDirectionWS = SafeNormalize( WorldViewDirection );

				inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float3 SH = SampleSH(inputData.normalWS.xyz);
				#else
					float3 SH = input.lightmapUVOrVertexSH.xyz;
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, input.dynamicLightmapUV.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#elif !defined(LIGHTMAP_ON) && (defined(PROBE_VOLUMES_L1) || defined(PROBE_VOLUMES_L2))
					inputData.bakedGI = SAMPLE_GI( SH, GetAbsolutePositionWS(inputData.positionWS),
						inputData.normalWS,
						inputData.viewDirectionWS,
						input.positionCS.xy,
						input.probeOcclusion,
						inputData.shadowMask );
				#else
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#endif

				inputData.normalizedScreenSpaceUV = NormalizedScreenSpaceUV;

				#if defined(DEBUG_DISPLAY)
					#if defined(DYNAMICLIGHTMAP_ON)
						inputData.dynamicLightmapUV = input.dynamicLightmapUV.xy;
						#endif
					#if defined(LIGHTMAP_ON)
						inputData.staticLightmapUV = input.lightmapUVOrVertexSH.xy;
					#else
						inputData.vertexSH = SH;
					#endif
				#endif

				#ifdef _DBUFFER
					ApplyDecal(input.positionCS,
						BaseColor,
						Specular,
						inputData.normalWS,
						Metallic,
						Occlusion,
						Smoothness);
				#endif

				BRDFData brdfData;
				InitializeBRDFData
				(BaseColor, Metallic, Specular, Smoothness, Alpha, brdfData);

				Light mainLight = GetMainLight(inputData.shadowCoord, inputData.positionWS, inputData.shadowMask);
				half4 color;
				MixRealtimeAndBakedGI(mainLight, inputData.normalWS, inputData.bakedGI, inputData.shadowMask);
				color.rgb = GlobalIllumination(brdfData, inputData.bakedGI, Occlusion, inputData.positionWS, inputData.normalWS, inputData.viewDirectionWS);
				color.a = Alpha;

				return PackGBuffersBRDFData(brdfData, inputData, Smoothness, Emission + color.rgb, Occlusion);
			}

			ENDHLSL
		}

		Pass
		{

			Name "SceneSelectionPass"
			Tags { "LightMode"="SceneSelectionPass" }

			Cull Off
			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

			#define SCENESELECTIONPASS 1

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			struct SurfaceDescription
			{
				float Alpha;
				float AlphaClipThreshold;
			};

			PackedVaryings VertexFunction(Attributes input  )
			{
				PackedVaryings output;
				ZERO_INITIALIZE(PackedVaryings, output);

				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_TARGET
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				surfaceDescription.Alpha = 1;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
					clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = 0;

				#ifdef SCENESELECTIONPASS
					outColor = half4(_ObjectId, _PassValue, 1.0, 1.0);
				#elif defined(SCENEPICKINGPASS)
					outColor = _SelectionID;
				#endif

				return outColor;
			}

			ENDHLSL
		}

		Pass
		{

			Name "ScenePickingPass"
			Tags { "LightMode"="Picking" }

			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

		    #define SCENEPICKINGPASS 1

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}

			struct SurfaceDescription
			{
				float Alpha;
				float AlphaClipThreshold;
			};

			PackedVaryings VertexFunction(Attributes input  )
			{
				PackedVaryings output;
				ZERO_INITIALIZE(PackedVaryings, output);

				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_251_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g1 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g1 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g1 = ( 1.0 * _Time.y * appendResult10_g1 + appendResult11_g1);
				float simplePerlin2D17_g1 = snoise( panner13_g1*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g1 = simplePerlin2D17_g1*0.5 + 0.5;
				float temp_output_148_0 = ( WindPower * ( simplePerlin2D17_g1 * WindBurstsPower ) );
				float BaseWindColor203 = input.effectColor.g;
				float saferPower131 = abs( ( 1.0 - BaseWindColor203 ) );
				float4 temp_cast_0 = (pow( saferPower131 , _WindTrunkPosition )).xxxx;
				float4 temp_output_177_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult124 = (float3(( ( sin( temp_output_251_0 ) * temp_output_148_0 ) * temp_output_177_0 ).r , 0.0 , ( ( cos( temp_output_251_0 ) * ( temp_output_148_0 * 0.5 ) ) * temp_output_177_0 ).r));
				float3 BaseWind163 = ( appendResult124 * _WindMultiplier );

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = BaseWind163;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );
				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_TARGET
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				surfaceDescription.Alpha = 1;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
						clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = 0;

				#ifdef SCENESELECTIONPASS
					outColor = half4(_ObjectId, _PassValue, 1.0, 1.0);
				#elif defined(SCENEPICKINGPASS)
					outColor = _SelectionID;
				#endif

				return outColor;
			}

			ENDHLSL
		}

		Pass
		{

			Name "MotionVectors"
			Tags { "LightMode"="MotionVectors" }

			ColorMask RG

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _NORMALMAP 1

			#pragma vertex vert
			#pragma fragment frag

            #define SHADERPASS SHADERPASS_MOTION_VECTORS

            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
				#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
			#endif

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MotionVectorsCommon.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 positionOld : TEXCOORD4;
				#if _ADD_PRECOMPUTED_VELOCITY
					float3 alembicMotionVector : TEXCOORD5;
				#endif

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 positionCSNoJitter : TEXCOORD0;
				float4 previousPositionCSNoJitter : TEXCOORD1;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Color;
			float4 _MainTex_ST;
			float4 _2ndColor;
			float4 _LayerAlbedoMap_ST;
			float4 _BumpMap_ST;
			float4 _LayerNormalMap_ST;
			float4 _DetailMetallicGlossMap_ST;
			float4 _MetallicROcclusionGSmoothnessA_ST;
			float _WindTrunkContrast;
			float _OcclusionPower;
			float _LayerSmoothnessPower;
			float _SmoothnessPower;
			float _LayerMetallicPower;
			float _MetallicPower;
			float _BlendNormals;
			float _LayerContrast;
			float _LayerPower;
			float _LayerPosition;
			float _LayerOcclusionPower;
			float _2ndNormalPower;
			float _UseVertexColor;
			float _NormalPower;
			float _WindMultiplier;
			float _WindTrunkPosition;
			float _LayerThreshold;
			float _VertexOcclusionPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				#if defined(APLICATION_SPACE_WARP_MOTION)
					// We do not need jittered position in ASW
					output.positionCSNoJitter = mul(_NonJitteredViewProjMatrix, mul(UNITY_MATRIX_M, input.positionOS));;
					output.positionCS = output.positionCSNoJitter;
				#else
					// Jittered. Match the frame.
					output.positionCS = vertexInput.positionCS;
					output.positionCSNoJitter = mul( _NonJitteredViewProjMatrix, mul( UNITY_MATRIX_M, input.positionOS));
				#endif

				float4 prevPos = ( unity_MotionVectorsParams.x == 1 ) ? float4( input.positionOld, 1 ) : input.positionOS;

				#if _ADD_PRECOMPUTED_VELOCITY
					prevPos = prevPos - float4(input.alembicMotionVector, 0);
				#endif

				output.previousPositionCSNoJitter = mul( _PrevViewProjMatrix, mul( UNITY_PREV_MATRIX_M, prevPos ) );

				ApplyMotionVectorZBias( output.positionCS );
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float Alpha = 1;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(APLICATION_SPACE_WARP_MOTION)
					return float4( CalcAswNdcMotionVectorFromCsPositions( input.positionCSNoJitter, input.previousPositionCSNoJitter ), 1 );
				#else
					return float4( CalcNdcMotionVectorFromCsPositions( input.positionCSNoJitter, input.previousPositionCSNoJitter ), 0, 0 );
				#endif
			}
			ENDHLSL
		}

	}
	Fallback Off
}
