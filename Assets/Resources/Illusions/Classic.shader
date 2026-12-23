Shader "Illusions/classics/Classic"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
        _Variant ("Variant", Float) = 0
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

            float _Variant;

            float3 illusion(float2 p, float t)
            {
                float k = _Variant;
                float2 q = p * 2.2;
                float2 f = frac(q) - 0.5;
                float2 id = floor(q);
                float d = length(f) * 1.0;
                float h = 0.33 + 0.12 * k;
                if (k < 1.5) {
                    f = float2(abs(p.x) < 0.3 ? p.x : abs(p.x) - 0.6, p.y) * 1.62;
                    d = length(f);
                }
                else if (k < 3.5) {
                    d = length(f);
                    h = k > 2.5 ? hash(id) : 0.4;
                }
                else if (k < 4.5) {
                    d = min(abs(q.x) + abs(q.y), 9.0);
                    d = abs(f.x) + abs(f.y);
                    h = 0.3;
                }
                else if (k < 5.5) {
                    d = max(abs(f.x), abs(f.y));
                    h = 0.9;
                }
                else if (k < 6.5) {
                    d = (abs(p.x) + abs(p.y)) * 0.8;
                    h = 0.3;
                }
                else {
                    d = max(abs(f.x) + abs(f.y), 0.12);
                    h = 0.0;
                }
                float3 c = 0.15 + 0.85 * hue(h);
                float n = 9.0;
                float v = smoothstep(0.44, 0.56, abs(frac(d * n - t * 0.05) - 0.5) * 2.0);
                return c * v * (k < 3.5 ? step(length(f), 0.49) : 1.0);
            }

            KI_FRAG
            ENDCG
        }
    }
}
