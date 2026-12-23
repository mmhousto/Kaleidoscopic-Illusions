Shader "Illusions/synthwave/PixelRain"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
    }
    SubShader
    {
        Cull Off ZWrite Off ZTest Always
        Pass
        {
            CGPROGRAM
            #pragma target 3.5
            #pragma vertex KIVert
            #pragma fragment KIFrag
            #include "../../Shaders/KICommon.cginc"

            float3 illusion(float2 p, float t)
            {
                float2 g = p * float2(18.0, 18.0);
                float2 id = floor(g);
                float2 f = abs(frac(g) - 0.5);
                float h = hash(float2(id.x, 3.0));
                float y = frac(id.y / 36.0 + t * (0.08 + 0.12 * h) + h * 7.0);
                float v = pow(y, 5.0);
                float b = step(0.25, hash(id));
                float3 k = lerp(float3(1.0, 0.2, 0.75), float3(0.15, 0.95, 1.0), h);
                return float3(0.03, 0.01, 0.08) + k * v * b * smoothstep(0.46, 0.38, max(f.x, f.y)) + 0.7 * smoothstep(0.96, 1.0, y) * b * smoothstep(0.46, 0.38, max(f.x, f.y));
            }

            KI_FRAG
            ENDCG
        }
    }
}
