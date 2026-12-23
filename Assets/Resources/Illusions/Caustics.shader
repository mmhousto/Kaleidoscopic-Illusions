Shader "Illusions/ocean/Caustics"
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
                float2 q = p * 2.6;
                float2 w = q;
                float v = 0.0;
                for (int i = 0; i < 4; i++) {
                    float k = float(i);
                    w = rot(w, 0.9) + float2(sin(w.y * 1.3 + t * 0.4 + k), cos(w.x * 1.1 - t * 0.33 + k * 2.0)) * 0.85;
                    v += 1.0 - abs(sin(w.x * 1.1) * cos(w.y * 0.9)) * 1.0;
                }
                v = v / 4.0;
                float e = pow(sat(v), 5.0);
                return lerp(float3(0.0, 0.2, 0.38), float3(0.05, 0.5, 0.62), v) + float3(0.75, 1.0, 0.95) * e * 1.5;
            }

            KI_FRAG
            ENDCG
        }
    }
}
