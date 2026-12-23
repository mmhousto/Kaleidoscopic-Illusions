Shader "Illusions/clockwork/BrassIris"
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
                float r = length(p);
                float open = 0.42 + 0.2 * sin(t * 0.5);
                float3 c = float3(0.0, 0.0, 0.0);
                float best = 0.0;
                float3 inner = hue(r * 1.2 - t * 0.05) * (0.25 + 0.5 * sat(1.0 - r));
                float n = 9.0;
                float e = 10.0;
                float id = 0.0;
                float2 bq = p;
                for (int i = 0; i < 9; i++) {
                    float a = float(i) * 6.28318 / n + open * 1.3;
                    float2 q = rot(p, -a);
                    float d = q.x + 0.25 * q.y * q.y - open;
                    if (q.y > -0.35 * r && d > 0.0 && d < e) {
                        e = d;
                        id = float(i);
                        bq = q;
                    }
                }
                float edge = -10.0;
                for (int j = 0; j < 9; j++) {
                    float2 q = rot(p, -(float(j) * 6.28318 / n + open * 1.3));
                    edge = max(edge, q.x + 0.25 * q.y * q.y - open);
                }
                float3 b = lerp(float3(0.86, 0.62, 0.28), float3(0.55, 0.32, 0.16), sat(e * 1.6));
                b *= 0.82 + 0.12 * sin(bq.y * 120.0) * 0.5 + 0.18 * cos(id * 2.1);
                b *= 0.55 + 0.45 * smoothstep(0.0, 0.035, e);
                c = lerp(inner, b, smoothstep(-0.004, 0.004, edge));
                float rv = length(float2(modp(atan2(p.y, p.x), 0.6981) - 0.349, 0.0)) * r;
                c = lerp(c, float3(0.3, 0.17, 0.1), smoothstep(0.93, 0.945, r));
                c = lerp(c, float3(1.0, 0.82, 0.45) * (0.7 + 0.3 * sat(p.y)), smoothstep(0.035, 0.028, length(float2(rv, r - 1.05))));
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
