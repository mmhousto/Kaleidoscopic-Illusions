Shader "Illusions/op_art/BreathingSquares"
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
                float v = 0.0;
                float2 q = p;
                float s = 0.0;
                for (int i = 0; i < 18; i++) {
                    q = rot(p, float(i) * (0.16 + 0.14 * sin(t * 0.3)));
                    float d = max(abs(q.x), abs(q.y)) - 1.75 * pow(0.84, float(i));
                    v = lerp(v, modp(float(i), 2.0), smoothstep(0.006, -0.006, d));
                }
                return mono(v);
            }

            KI_FRAG
            ENDCG
        }
    }
}
