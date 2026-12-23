Shader "Illusions/candy/CandyStripes"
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
                float2 q = kaleido(p, 6.0, t * 0.06);
                float r = length(q);
                float w = q.x * 1.0 + 0.16 * sin(q.y * 9.0 + t * 0.7);
                float s = frac(w * 5.0 - t * 0.25);
                float3 c = s < 0.5 ? float3(0.93, 0.1, 0.22) : float3(1.0, 0.97, 0.95);
                float e = abs(s - 0.5);
                float th = smoothstep(0.03, 0.06, abs(s - 0.75));
                c = lerp(float3(0.2, 0.72, 0.4), c, th);
                c *= 0.8 + 0.2 * smoothstep(0.0, 0.12, min(e, 0.5 - e));
                return c * (1.05 - 0.2 * sat(r * 0.6)) + 0.12 * smoothstep(0.1, 0.0, abs(q.y - 0.12 * r));
            }

            KI_FRAG
            ENDCG
        }
    }
}
