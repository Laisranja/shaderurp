// Versao URP (Universal Render Pipeline) do shader de dissolucao.
// Efeito: dissolucao com borda emissiva + Fresnel + movimento de UV.
Shader "Aluno/DissolucaoHolograficaURP"
{
    Properties
    {
        [MainTexture] _MainTex ("Textura base", 2D) = "white" {}
        [MainColor] _Color ("Cor base", Color) = (1,1,1,1)

        [Header(Dissolucao)]
        _NoiseTex ("Textura de ruido (mascara)", 2D) = "white" {}
        _NoiseScale ("Escala do ruido", Float) = 1
        _ScrollSpeed ("Velocidade de movimento do ruido", Float) = 0.1
        _DissolveAmount ("Limite de dissolucao", Range(0,1)) = 0.3
        [Toggle] _AutoAnimate ("Animar dissolucao automaticamente", Float) = 1
        _AnimSpeed ("Velocidade da animacao", Float) = 0.8

        [Header(Borda emissiva)]
        _EdgeWidth ("Largura da borda", Range(0.001,0.5)) = 0.1
        [HDR] _EdgeColor ("Cor da borda", Color) = (0,1,1,1)
        _EdgeIntensity ("Intensidade da borda", Float) = 2

        [Header(Fresnel)]
        [HDR] _FresnelColor ("Cor do Fresnel", Color) = (0.2,0.6,1,1)
        _FresnelPower ("Expoente do Fresnel", Range(0.5,8)) = 3
        _FresnelIntensity ("Intensidade do Fresnel", Float) = 1
    }

    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" }

        Pass
        {
            Name "ForwardUnlit"
            Tags { "LightMode"="UniversalForward" }
            Cull Off   // mostra o interior do objeto quando ele dissolve

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);  SAMPLER(sampler_MainTex);
            TEXTURE2D(_NoiseTex); SAMPLER(sampler_NoiseTex);

            // Todas as propriedades num CBUFFER (compativel com o SRP Batcher)
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _NoiseTex_ST;
                float4 _Color;
                float4 _EdgeColor;
                float4 _FresnelColor;
                float _NoiseScale;
                float _ScrollSpeed;
                float _DissolveAmount;
                float _AutoAnimate;
                float _AnimSpeed;
                float _EdgeWidth;
                float _EdgeIntensity;
                float _FresnelPower;
                float _FresnelIntensity;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float2 uv         : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv         : TEXCOORD0;
                float3 normalWS   : TEXCOORD1;
                float3 positionWS : TEXCOORD2;
            };

            // Vertex shader: posiciona o vertice e repassa dados interpolados
            Varyings vert (Attributes v)
            {
                Varyings o;
                o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
                o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
                o.normalWS   = TransformObjectToWorldNormal(v.normalOS);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            // Fragment shader: define a cor ou descarta o fragmento
            half4 frag (Varyings i) : SV_Target
            {
                // 1) Ruido com UV em movimento (usa tempo)
                float2 nuv = i.uv * _NoiseScale + float2(_Time.y * _ScrollSpeed, _Time.y * _ScrollSpeed * 0.5);
                float n = SAMPLE_TEXTURE2D(_NoiseTex, sampler_NoiseTex, nuv).r;

                // 2) Limite: manual ou animado com senoide (0..1)
                float animado = sin(_Time.y * _AnimSpeed) * 0.5 + 0.5;
                float t = lerp(_DissolveAmount, animado, _AutoAnimate);

                // Remapeia: t=0 nao corta nada, t=1 corta tudo
                float limite = lerp(-_EdgeWidth, 1.0, t);
                float d = n - limite;

                // 3) Recorte de pixels
                clip(d);

                // 4) Borda emissiva
                float edge = 1.0 - saturate(d / _EdgeWidth);

                // 5) Fresnel
                float3 N = normalize(i.normalWS);
                float3 V = normalize(_WorldSpaceCameraPos - i.positionWS);
                float fres = pow(1.0 - saturate(abs(dot(N, V))), _FresnelPower);

                // 6) Composicao final
                float4 base = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv) * _Color;
                float3 col = base.rgb
                           + fres * _FresnelColor.rgb * _FresnelIntensity
                           + edge * _EdgeColor.rgb * _EdgeIntensity;
                return half4(col, 1);
            }
            ENDHLSL
        }
    }
}
