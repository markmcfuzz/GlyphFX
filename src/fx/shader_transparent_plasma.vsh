// ----------------------------------------------------------------------------
// GlyphFX | fx/shader_transparent_plasma.vsh
//
// Vertex shader for shader_transparent_plasma.
// Ported from shaders/vsh/transparent_plasma_m.vsh (the per-node skinning
// blend is dropped - 3ds Max handles mesh transforms itself, same as every
// other GlyphFX shader).  The constants it reads are set up by
// rasterizer_plasma_energy_draw (OpenCE, rasterizer_xbox_plasma_energy.c).
//
//   D0.rgb = view-angle tint:       lerp(ParallelTintColor,  PerpendicularTintColor,  NdotV)
//   D0.a   = view-angle brightness: lerp(ParallelBrightness, PerpendicularBrightness, NdotV)
//            * intensity (Intensity Source's A-D Out ^ Intensity Exponent)
//            (the tag also multiplies this by 1-fog in-engine; dropped here -
//            no fog uniforms are bound in the Max viewport, same as every
//            other GlyphFX shader)
//   T0/T1  = noise volume coordinates: the vertex's MODEL-space position in
//            world units * noise map scale + the animation's move.  Built
//            from the un-offset position, as the original (V_POSITION, not
//            R_POSITION), so the pattern sticks to the model.
// ----------------------------------------------------------------------------

// The toolkit imports 1 Halo world unit as 100 3ds Max units.
#define PLASMA_MAX_UNITS_PER_WORLD_UNIT 100.0

// An A-D Out value for an Intensity/Offset Source (1-4 = A-D Out).
float PlasmaFunctionOut(int source)
{
    if (source == 1) return ObjectFunctionA;
    if (source == 2) return ObjectFunctionB;
    if (source == 3) return ObjectFunctionC;
    return ObjectFunctionD;
}

// pow() as the engine's C pow(): HLSL's pow(0, e) is exp2(log2(0) * e),
// NaN for e = 0.
float PlasmaPow(float x, float e)
{
    if (x <= 0.0) return e == 0.0 ? 1.0 : 0.0;
    return pow(abs(x), e);
}

// How far a noise map has moved after AnimationTime: time / period *
// direction (0 without Animation Preview, or with a period of 0).  With
// AnimationLoopLength the move over the loop is rounded, per axis, to whole
// repeats of the noise volume (it wraps every 1 on each axis), so the loop
// has no jump; if that is 0 on every axis it keeps the game's speed.
float3 NoiseMove(float period, float3 direction)
{
    if (!AnimationPreview || period == 0.0) return (float3)0;
    float3 perSecond = direction / period;
    if (AnimationLoopLength > 0.0)
    {
        float3 repeats = round(perSecond * AnimationLoopLength);
        if (any(repeats != 0.0))
            return AnimationTime * repeats / AnimationLoopLength;
    }
    return AnimationTime * perSecond;
}

TP_VS_OUTPUT VS_Main(TP_VS_INPUT v)
{
    TP_VS_OUTPUT o;

    float3 wPos    = mul(v.position, matW).xyz;
    float3 wNormal = normalize(mul(v.normal, (float3x3)matWIT));
    float3 V       = normalize(ViewIXf[3].xyz - wPos);

    // Intensity and offset (rasterizer_plasma_energy_draw): with a source,
    // A-D Out ^ exponent (times Offset Amount for the offset); without one,
    // intensity 1 and no offset at all.  An offset under 0.0005 world units
    // (negative ones too) is dropped.
    float intensity = 1.0;
    if (IntensitySource >= 1 && IntensitySource <= 4)
        intensity = PlasmaPow(PlasmaFunctionOut(IntensitySource), IntensityExponent);

    float offset = 0.0;
    if (OffsetSource >= 1 && OffsetSource <= 4)
        offset = PlasmaPow(PlasmaFunctionOut(OffsetSource), OffsetExponent) * OffsetAmount;
    if (offset < 0.0005) offset = 0.0;

    // The offset pushes the surface off the geometry along the normal.
    // Applied in object space (assumes a 1:1 object/world scale) because the
    // Max DirectX Shader material only exposes matWVP combined, not a
    // standalone view-projection matrix to re-project an offset world position.
    float3 offsetPosObj = v.position.xyz
                        + normalize(v.normal) * offset * PLASMA_MAX_UNITS_PER_WORLD_UNIT;
    o.clipPos = mul(float4(offsetPosObj, 1.0), matWVP);

    float NdotV = dot(wNormal, V);
    o.D0 = saturate(float4(
        lerp(ParallelTintColor.rgb, PerpendicularTintColor.rgb, NdotV),
        lerp(ParallelBrightness,    PerpendicularBrightness,    NdotV) * intensity));

    // Noise animation: each noise map moves along its direction by
    // time / period, in noise map repeats.
    float3 primaryMove   = NoiseMove(PrimaryAnimationPeriod,
                                     float3(PrimaryAnimationDirectionI,
                                            PrimaryAnimationDirectionJ,
                                            PrimaryAnimationDirectionK));
    float3 secondaryMove = NoiseMove(SecondaryAnimationPeriod,
                                     float3(SecondaryAnimationDirectionI,
                                            SecondaryAnimationDirectionJ,
                                            SecondaryAnimationDirectionK));

    // Noise coordinates: model position (world units) * scale + move, i.e.
    // the scale is repeats per world unit.  The engine packs the offset into
    // the primary map's X row (C_TEXTURE0_XFORM_X.z), so T0.x also gets
    // z * offset - kept, though it is tiny.
    float3 mPos = v.position.xyz / PLASMA_MAX_UNITS_PER_WORLD_UNIT;
    o.T0 = mPos * PrimaryNoiseMapScale   + primaryMove;
    o.T0.x += mPos.z * offset;
    o.T1 = mPos * SecondaryNoiseMapScale + secondaryMove;

    return o;
}
