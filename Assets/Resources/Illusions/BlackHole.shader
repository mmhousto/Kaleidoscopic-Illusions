Shader "Illusions/space/BlackHole"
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
                float bend = 0.09 / (r * r + 0.03);
                float2 q = p * (1.0 - bend * 0.55);
                float2 e = float2(q.x, q.y * 2.9);
                float d = length(e);
                float a = atan2(e.y, e.x);
                float disk = smoothstep(0.32, 0.48, d) * smoothstep(1.35, 0.55, d);
                float sw = 0.6 + 0.4 * sin(d * 26.0 - a * 3.0 - t * 1.1) * vnoise(float2(a * 3.0 + 9.0, d * 5.0 - t * 0.2));
                float3 c = stars(q * 8.0, t) + lerp(float3(1.0, 0.35, 0.08), float3(1.0, 0.88, 0.62), smoothstep(1.0, 0.4, d)) * disk * sw * (1.0 + 0.55 * cos(a));
                c *= smoothstep(0.245, 0.27, r);
                return tone(c * 1.4 + float3(1.0, 0.7, 0.4) * 0.006 / (abs(r - 0.275) + 0.006));
            }

            KI_FRAG
            ENDCG
        }
    }
}
