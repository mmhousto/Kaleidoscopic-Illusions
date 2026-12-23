Shader "Illusions/ocean/BubbleRise"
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
                float3 c = lerp(float3(0.0, 0.08, 0.2), float3(0.05, 0.4, 0.55), sat(p.y * 0.5 + 0.5));
                for (int i = 0; i < 4; i++) {
                    float k = float(i);
                    float s = 2.0 + k * 1.3;
                    float2 q = p * s;
                    q.y -= t * (0.22 + 0.06 * k);
                    float2 id = floor(q);
                    float h = hash(id + k * 17.0);
                    float2 f = frac(q) - 0.5;
                    f.x += 0.18 * sin(t * 0.8 + h * 6.28);
                    float R = 0.12 + 0.2 * h;
                    float d = length(f);
                    c += float3(0.6, 0.95, 1.0) * (smoothstep(R, R - 0.02, d) * pow(d / R, 5.0) * 0.55 + 0.5 * smoothstep(0.05, 0.0, length(f - float2(-0.35, 0.35) * R))) ;
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
