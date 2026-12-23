Shader "Illusions/jewels/OpalFire"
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
                float3 v = voronoi(p * 2.6 + 0.3 * float2(sin(t * 0.1), cos(t * 0.12)), t * 0.15);
                float n = fbm(p * 2.2 + t * 0.06);
                float3 c = lerp(float3(0.75, 0.85, 0.9), float3(0.95, 0.85, 0.88), n);
                float fl = smoothstep(0.35, 0.8, 0.5 + 0.5 * sin(v.z * 30.0 + n * 7.0 + t * 0.35));
                c = lerp(c, hue(v.z * 2.0 + n * 1.6 + t * 0.03) * 1.05, fl * 0.85);
                c += 0.25 * smoothstep(0.5, 0.0, v.x);
                return c * (0.8 + 0.2 * smoothstep(0.0, 0.12, v.y));
            }

            KI_FRAG
            ENDCG
        }
    }
}
