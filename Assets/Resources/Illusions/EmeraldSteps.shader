Shader "Illusions/jewels/EmeraldSteps"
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
                float a = t * 0.03;
                float2 q = rot(p, a);
                float3 c = float3(0.0, 0.08, 0.06);
                for (int i = 0; i < 14; i++) {
                    float k = float(i);
                    float s = 1.9 * pow(0.83, k);
                    float2 d = abs(rot(q, 0.05 * k * sin(t * 0.3))) / float2(0.72, 1.0);
                    float m = max(max(d.x, d.y), (d.x + d.y) * 0.72);
                    float2 dir = d.x > d.y ? float2(sign(q.x), 0.0) : float2(0.0, sign(q.y));
                    float corner = step(max(d.x, d.y), (d.x + d.y) * 0.72);
                    float li = 0.5 + 0.5 * sin(dot(dir, float2(1.3, 2.1)) + corner * 1.6 + k * 1.25 - t * 0.45);
                    float3 f = lerp(float3(0.0, 0.22, 0.13), float3(0.35, 1.0, 0.6), li);
                    f += 0.4 * smoothstep(0.02, 0.0, abs(m - s) - 0.002);
                    c = lerp(c, f, smoothstep(0.004, -0.004, m - s));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
