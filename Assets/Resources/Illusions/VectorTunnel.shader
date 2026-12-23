Shader "Illusions/synthwave/VectorTunnel"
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
                float2 q = rot(p, 0.35 * sin(t * 0.17));
                float a = atan2(q.y, q.x);
                float r = length(q) * cos(modp(a, 0.7854) - 0.3927) ;
                float z = 0.5 / max(r, 0.01) + t * 0.6;
                float lw = 0.03 + 0.012 / max(r, 0.02);
                float l = smoothstep(lw, 0.0, abs(frac(z) - 0.5));
                float an = abs(frac(a / 0.7854) - 0.5);
                float e = smoothstep(0.02 / max(length(q), 0.02), 0.0, (0.5 - an));
                float3 h = lerp(float3(1.0, 0.1, 0.7), float3(0.1, 0.85, 1.0), 0.5 + 0.5 * sin(floor(z) * 1.3));
                return float3(0.03, 0.0, 0.08) + h * (l + e * 0.7) * smoothstep(0.02, 0.5, r);
            }

            KI_FRAG
            ENDCG
        }
    }
}
