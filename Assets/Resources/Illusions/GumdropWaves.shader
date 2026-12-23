Shader "Illusions/candy/GumdropWaves"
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
                float3 c = float3(0.55, 0.85, 0.95);
                for (int i = 0; i < 13; i++) {
                    float k = float(i);
                    float y = 1.75 - 0.3 * k + 0.07 * sin(p.x * 2.2 + t * 0.6 + k * 0.8);
                    float x = p.x * 3.0 + 0.5 * modp(k, 2.0) + 0.12 * sin(t * 0.35 + k);
                    float id = floor(x);
                    float2 f = float2(frac(x) - 0.5, (p.y - y) * 3.0);
                    float d = length(float2(f.x, max(f.y, 0.0))) - 0.46;
                    float3 b = hue(hash(float2(id, k)) + 0.02) * 0.75 + 0.22;
                    b *= 0.72 + 0.4 * sat(f.y + 0.4);
                    b += 0.45 * smoothstep(0.14, 0.02, length(f - float2(-0.16, 0.2)));
                    b += 0.22 * step(0.86, hash(floor(f * 18.0) + id * 7.0 + k * 31.0));
                    c = lerp(c, c * 0.6, 0.6 * smoothstep(0.16, 0.0, d) * step(f.y, 0.6));
                    c = lerp(c, b, smoothstep(0.03, -0.03, f.y < -1.2 ? 1.0 : d));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
