Shader "Illusions/synthwave/ArcadePlasma"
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
                float2 q = floor(p * 36.0) / 36.0;
                float v = sin(q.x * 6.0 + t * 0.7) + sin(q.y * 7.0 - t * 0.5) + sin((q.x + q.y) * 5.0 + t * 0.4) + sin(length(q + float2(0.4 * sin(t * 0.3), 0.3)) * 9.0 - t);
                v = floor(v * 3.0) / 3.0;
                float2 f = abs(frac(p * 36.0) - 0.5);
                return hue(v * 0.16 + 0.75) * (0.7 + 0.3 * sin(v * 3.0)) * smoothstep(0.5, 0.4, max(f.x, f.y));
            }

            KI_FRAG
            ENDCG
        }
    }
}
