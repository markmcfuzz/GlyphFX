// ----------------------------------------------------------------------------
// GlyphFX | fx/shader_transparent_plasma.params.fxh
//
// All UI-exposed parameters for shader_transparent_plasma.
// Field names, grouping and help text below are transcribed directly from
// Guerrilla's shader_transparent_plasma tag editor (screenshot supplied by
// Mark, 2026-07-20) so this file doubles as an accurate reference of the real
// tag schema, not just a viewport control panel.  Every tag field is present
// with its exact name even where the 3ds Max viewport can't act on it (no
// time source, no game object) - those are called out per-field below rather
// than hidden, since this file is also used to document the tag layout for
// another project.
//
//   Guerrilla group          → UIGroup here
//   "plasma shader"          → (top-level tag, base Shader fields + groups below)
//   "intensity"               "Intensity"           - how bright the plasma is
//   "offset"                  "Offset"              - how far it extends off the mesh
//   "color"                   "Color"               - tint color + Fresnel brightness
//   "primary noise map"        "Primary Noise Map"
//   "secondary noise map"      "Secondary Noise Map"
//
// "Intensity/Offset Source" read the object's A-D Out function values.  In
// the viewport those are the A-D Out sliders under Animation Preview (the
// toolkit sets them): Intensity Source scales the brightness by
// A-D Out ^ Intensity Exponent, Offset Source pushes the surface out by
// A-D Out ^ Offset Exponent * Offset Amount, as in the engine.  With a source
// and its slider at 0 the plasma is invisible / not offset, as in game while
// that function is 0.  "Tint Color Source" picks one of the object's runtime
// colors, which the viewport has no equivalent for: not implemented.
//
// ── NOISE MAPS ───────────────────────────────────────────────────────────────
// The two noise maps are 3D textures in the engine.  In 3ds Max they are the
// bitmap's source image, either a plate (a single row of N square Z slices
// framed by key-coloured dividers, e.g. shaders/resources/plasma shield
// noise.png: 32 slices of 32x32, 3px dividers, 4px top/bottom margin) or a
// plain image (a 3D texture of depth 1), sampled whole.  Slice Count is the
// bitmap's depth: 1 = plain image, N = plate of N slices; 0 (default) =
// guess from the image's shape (a plate is at least twice as wide as tall)
// and count the slices from it.  Border Texels describe a plate's dividers.
// A third layout, the volume atlas (Atlas Columns > 0), is a near-square grid
// of the slices that the toolkit builds from the bitmap tag: a long one-row
// plate loses detail along its length when the viewport's texture size limit
// shrinks it, a square grid shrinks evenly.
// These are GlyphFX viewport parameters, NOT shader tag data.
// ----------------------------------------------------------------------------

#ifndef GLYPHFX_TRANSPARENT_PLASMA_PARAMS_FXH
#define GLYPHFX_TRANSPARENT_PLASMA_PARAMS_FXH

#ifndef SHOW_TAG_FIELDS
#define SHOW_TAG_FIELDS 0
#endif

// ----------------------------------------------------------------------------
// Shader General Fields  (base "Shader" tag struct)
// ----------------------------------------------------------------------------
bool SimpleParameterization
<
    string UIName  = "Simple Parameterization";
    string UIGroup = "Shader General Fields";
    int    UIOrder = 0;
> = false;

bool IgnoreNormals
<
    string UIName  = "Ignore Normals";
    string UIGroup = "Shader General Fields";
    int    UIOrder = 1;
> = false;

bool TransparentLit
<
    string UIName  = "Transparent Lit";
    string UIGroup = "Shader General Fields";
    int    UIOrder = 2;
> = false;

int DetailLevel
<
    string UIName   = "Detail Level  [0=High 1=Medium 2=Low 3=Turd]";
    string UIGroup  = "Shader General Fields";
    string UIWidget = "slider";
    int    UIOrder = 3;
    float  UIMin = 0; float UIMax = 3; float UIStep = 1;
> = 0;

float Power
<
    string UIName   = "Power";
    string UIGroup  = "Shader General Fields";
    string UIWidget = "slider";
    int    UIOrder = 4;
    float  UIMin = 0; float UIMax = 9999; float UIStep = 1;
> = 1;

float4 ColorOfEmittedLight
<
    string UIName   = "Color of Emitted Light";
    string UIGroup  = "Shader General Fields";
    string UIWidget = "Color";
    int    UIOrder = 5;
> = float4(0, 0, 0, 0);

float4 TintColor
<
    string UIName   = "Tint Color";
    string UIGroup  = "Shader General Fields";
    string UIWidget = "Color";
    int    UIOrder = 6;
> = float4(1, 1, 1, 1);

float MaterialType
<
    string UIName   = "Material Type";
    string UIGroup  = "Shader General Fields";
    string UIWidget = "slider";
    int    UIOrder = 7;
    float  UIMin = 0; float UIMax = 32; float UIStep = 1;
> = 0.0;

// ----------------------------------------------------------------------------
// Intensity - "Controls how bright the plasma is."
// Source 0 = none = full brightness; 1-4 = A-D Out ^ Intensity Exponent,
// multiplied into the brightness (C_BASE_MAP_XFORM_X/Y .w in the original).
// ----------------------------------------------------------------------------
int IntensitySource
<
    string UIName   = "Intensity Source  [0=None 1=A Out 2=B Out 3=C Out 4=D Out]";
    string UIGroup  = "Intensity";
    string UIWidget = "Spinner";
    int    UIOrder = 8;
    float  UIMin = 0; float UIMax = 4; float UIStep = 1;
> = 0;

float IntensityExponent
<
    string UIName   = "Intensity Exponent";
    string UIGroup  = "Intensity";
    string UIWidget = "slider";
    int    UIOrder = 9;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.01;
> = 1.0;

// ----------------------------------------------------------------------------
// Offset - "Controls how far the plasma energy extends from the model geometry."
// Source 0 = none = no offset at all, whatever Offset Amount is; 1-4 =
// A-D Out ^ Offset Exponent * Offset Amount, pushing the surface along its
// normal (see .vsh).  Under 0.0005 world units it is dropped.
// ----------------------------------------------------------------------------
int OffsetSource
<
    string UIName   = "Offset Source  [0=None 1=A Out 2=B Out 3=C Out 4=D Out]";
    string UIGroup  = "Offset";
    string UIWidget = "Spinner";
    int    UIOrder = 10;
    float  UIMin = 0; float UIMax = 4; float UIStep = 1;
> = 0;

float OffsetAmount
<
    string UIName   = "Offset Amount  (World Units)";
    string UIGroup  = "Offset";
    string UIWidget = "slider";
    int    UIOrder = 11;
    float  UIMin = -2; float UIMax = 2; float UIStep = 0.01;
> = 0.0;

float OffsetExponent
<
    string UIName   = "Offset Exponent";
    string UIGroup  = "Offset";
    string UIWidget = "slider";
    int    UIOrder = 12;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.01;
> = 1.0;

// ----------------------------------------------------------------------------
// Color - "Controls the tint color and Fresnel brightness effects."
// ----------------------------------------------------------------------------
float PerpendicularBrightness
<
    string UIName   = "Perpendicular Brightness  [0,1]";
    string UIGroup  = "Color";
    string UIWidget = "slider";
    int    UIOrder = 13;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

float4 PerpendicularTintColor
<
    string UIName   = "Perpendicular Tint Color";
    string UIGroup  = "Color";
    string UIWidget = "Color";
    int    UIOrder = 14;
> = float4(0, 0, 0, 1);

float ParallelBrightness
<
    string UIName   = "Parallel Brightness  [0,1]";
    string UIGroup  = "Color";
    string UIWidget = "slider";
    int    UIOrder = 15;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

float4 ParallelTintColor
<
    string UIName   = "Parallel Tint Color";
    string UIGroup  = "Color";
    string UIWidget = "Color";
    int    UIOrder = 16;
> = float4(0, 0, 0, 1);

int TintColorSource
<
    string UIName   = "Tint Color Source  [0=None 1=A Out 2=B Out 3=C Out 4=D Out]  (not implemented in viewport)";
    string UIGroup  = "Color";
    string UIWidget = "Spinner";
    int    UIOrder = 17;
    float  UIMin = 0; float UIMax = 4; float UIStep = 1;
> = 0;

// ----------------------------------------------------------------------------
// Primary Noise Map
// ----------------------------------------------------------------------------
float PrimaryAnimationPeriod
<
    string UIName   = "Primary Animation Period  (Seconds)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 18;
    float  UIMin = 0; float UIMax = 1000000; float UIStep = 0.1;
> = 1.0;

float PrimaryAnimationDirectionI
<
    string UIName   = "Primary Animation Direction (i)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 19;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float PrimaryAnimationDirectionJ
<
    string UIName   = "Primary Animation Direction (j)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 20;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float PrimaryAnimationDirectionK
<
    string UIName   = "Primary Animation Direction (k)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 21;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float PrimaryNoiseMapScale
<
    string UIName   = "Primary Noise Map Scale  (Repeats per World Unit)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 22;
    float  UIMin = 0; float UIMax = 200; float UIStep = 0.1;
> = 0.0;

// Toggles the texture off (samples a neutral 0.5/0.5/0.5/0.5 value instead) -
// 3ds Max has no "clear" button for an assigned bitmap, so this is the only
// way to simulate an unassigned/null noise map once one has been picked.
bool EnablePrimaryNoiseMap
<
    string UIName  = "Enable Primary Noise Map";
    string UIGroup = "Primary Noise Map";
    int    UIOrder = 23;
> = true;

Texture2D PrimaryNoiseMapTexture
<
    string UIName       = "Primary Noise Map  (plate or single image, see header comment)";
    string UIGroup      = "Primary Noise Map";
    string ResourceType = "2D";
    int    UIOrder = 24;
>;

int PrimaryNoiseSliceCount
<
    string UIName   = "Slice Count  (bitmap depth: 1 = Single Image, N = Plate, 0 = Auto)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 25;
    float  UIMin = 0; float UIMax = 256; float UIStep = 1;
> = 0;

float PrimaryNoiseBorderTexelsH
<
    string UIName   = "Plate Border Texels - Horizontal  (GlyphFX-only, not tag data)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 26;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.5;
> = 3.0;

float PrimaryNoiseBorderTexelsV
<
    string UIName   = "Plate Border Texels - Vertical  (GlyphFX-only, not tag data)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 27;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.5;
> = 4.0;

// Volume atlas (the toolkit builds it from the bitmap tag): the slices in a
// grid of Atlas Columns columns, slice z at column z % columns, row
// z / columns (row 0 at the top), each slice framed by a 1-texel gutter that
// repeats its opposite edge.  Needs Slice Count.  0 columns = no atlas.
// Slice Width/Height: the slice's size in texels, so the layout survives the
// viewport resizing the texture; 0 = take it from the texture's size.
int PrimaryNoiseAtlasColumns
<
    string UIName   = "Atlas Columns  (0 = No Atlas. GlyphFX-only, the toolkit sets it)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 28;
    float  UIMin = 0; float UIMax = 256; float UIStep = 1;
> = 0;

int PrimaryNoiseSliceWidth
<
    string UIName   = "Atlas Slice Width  (Texels, 0 = From Texture)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 29;
    float  UIMin = 0; float UIMax = 4096; float UIStep = 1;
> = 0;

int PrimaryNoiseSliceHeight
<
    string UIName   = "Atlas Slice Height  (Texels, 0 = From Texture)";
    string UIGroup  = "Primary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 30;
    float  UIMin = 0; float UIMax = 4096; float UIStep = 1;
> = 0;

// ----------------------------------------------------------------------------
// Secondary Noise Map
// ----------------------------------------------------------------------------
float SecondaryAnimationPeriod
<
    string UIName   = "Secondary Animation Period  (Seconds)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 31;
    float  UIMin = 0; float UIMax = 1000000; float UIStep = 0.1;
> = 1.0;

float SecondaryAnimationDirectionI
<
    string UIName   = "Secondary Animation Direction (i)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 32;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float SecondaryAnimationDirectionJ
<
    string UIName   = "Secondary Animation Direction (j)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 33;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float SecondaryAnimationDirectionK
<
    string UIName   = "Secondary Animation Direction (k)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 34;
    float  UIMin = -16; float UIMax = 16; float UIStep = 0.01;
> = 0.0;

float SecondaryNoiseMapScale
<
    string UIName   = "Secondary Noise Map Scale  (Repeats per World Unit)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 35;
    float  UIMin = 0; float UIMax = 200; float UIStep = 0.1;
> = 0.0;

// Toggles the texture off (samples a neutral 0.5/0.5/0.5/0.5 value instead) -
// 3ds Max has no "clear" button for an assigned bitmap, so this is the only
// way to simulate an unassigned/null noise map once one has been picked.
bool EnableSecondaryNoiseMap
<
    string UIName  = "Enable Secondary Noise Map";
    string UIGroup = "Secondary Noise Map";
    int    UIOrder = 36;
> = true;

Texture2D SecondaryNoiseMapTexture
<
    string UIName       = "Secondary Noise Map  (plate or single image, see header comment)";
    string UIGroup      = "Secondary Noise Map";
    string ResourceType = "2D";
    int    UIOrder = 37;
>;

int SecondaryNoiseSliceCount
<
    string UIName   = "Slice Count  (bitmap depth: 1 = Single Image, N = Plate, 0 = Auto)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 38;
    float  UIMin = 0; float UIMax = 256; float UIStep = 1;
> = 0;

//#if SHOW_TAG_FIELDS
float SecondaryNoiseBorderTexelsH
<
    string UIName   = "Plate Border Texels - Horizontal  (GlyphFX-only, not tag data)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 39;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.5;
> = 3.0;

float SecondaryNoiseBorderTexelsV
<
    string UIName   = "Plate Border Texels - Vertical  (GlyphFX-only, not tag data)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "slider";
    int    UIOrder = 40;
    float  UIMin = 0; float UIMax = 16; float UIStep = 0.5;
> = 4.0;

// Volume atlas (the toolkit builds it from the bitmap tag): the slices in a
// grid of Atlas Columns columns, slice z at column z % columns, row
// z / columns (row 0 at the top), each slice framed by a 1-texel gutter that
// repeats its opposite edge.  Needs Slice Count.  0 columns = no atlas.
// Slice Width/Height: the slice's size in texels, so the layout survives the
// viewport resizing the texture; 0 = take it from the texture's size.
int SecondaryNoiseAtlasColumns
<
    string UIName   = "Atlas Columns  (0 = No Atlas. GlyphFX-only, the toolkit sets it)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 41;
    float  UIMin = 0; float UIMax = 256; float UIStep = 1;
> = 0;

int SecondaryNoiseSliceWidth
<
    string UIName   = "Atlas Slice Width  (Texels, 0 = From Texture)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 42;
    float  UIMin = 0; float UIMax = 4096; float UIStep = 1;
> = 0;

int SecondaryNoiseSliceHeight
<
    string UIName   = "Atlas Slice Height  (Texels, 0 = From Texture)";
    string UIGroup  = "Secondary Noise Map";
    string UIWidget = "Spinner";
    int    UIOrder = 43;
    float  UIMin = 0; float UIMax = 4096; float UIStep = 1;
> = 0;
//#endif // SHOW_TAG_FIELDS

// ----------------------------------------------------------------------------
// Debug Parameters  (GlyphFX-only, not tag data)
//  0 = normal render
//  1 = primary noise map raw
//  2 = secondary noise map raw
//  3 = plasma mask (raw, before tint)
//  4 = view-angle tint (Diff.rgb)
//  5 = primary noise map alpha
//  6 = secondary noise map alpha
// ----------------------------------------------------------------------------
int DebugMode
<
    string UIName   = "Debug Mode  [0=Normal 1=Noise A 2=Noise B 3=Plasma Mask 4=View Tint 5=Noise A Alpha 6=Noise B Alpha]";
    string UIGroup  = "Debug Parameters";
    string UIWidget = "Spinner";
    int    UIOrder = 44;
    float  UIMin = 0; float UIMax = 6; float UIStep = 1;
> = 0;


// ----------------------------------------------------------------------------
// Animation Preview (Only for 3ds Max, not tag data)
// Plays the noise map animation (each noise map moving along its direction
// once per period) in the viewport, as the engine does.  The toolkit drives
// AnimationTime from the scene time.  With Animation Preview off nothing
// moves, as before.  The viewport only redraws an animated material parameter
// by itself while the Slate Material Editor is open.
// ----------------------------------------------------------------------------
bool AnimationPreview
<
    string UIName  = "Animation Preview";
    string UIGroup = "Animation Preview (Only for 3ds Max)";
    int    UIOrder = 45;
> = false;

// Game time in seconds.  A plain animatable float: key it, or wire it to the
// scene time with an expression controller (S = seconds).
float AnimationTime
<
    string UIName   = "Animation Time  (Seconds)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "Spinner";
    int    UIOrder = 46;
    float  UIMin = -1000000; float UIMax = 1000000; float UIStep = 0.01;
> = 0.0;

// Loop length in seconds, 0 = off.  The toolkit sets it to the timeline
// length ("Loop to Timeline"): each scroll then moves a whole
// number of texture repeats per axis in it, the nearest to the game's, so
// the timeline loops without a jump.  If that is 0 on every axis it keeps
// the game's speed (and the loop jumps).
float AnimationLoopLength
<
    string UIName   = "Animation Loop Length  (Seconds, 0 = Off)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "Spinner";
    int    UIOrder = 47;
    float  UIMin = 0; float UIMax = 1000000; float UIStep = 0.01;
> = 0.0;

// The object's A-D Out function values, for Intensity Source and Offset
// Source.  They apply with Animation Preview off too.  0 = idle.
float ObjectFunctionA
<
    string UIName   = "A Out  [0,1]  (preview of the object's function)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "slider";
    int    UIOrder = 48;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

float ObjectFunctionB
<
    string UIName   = "B Out  [0,1]  (preview of the object's function)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "slider";
    int    UIOrder = 49;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

float ObjectFunctionC
<
    string UIName   = "C Out  [0,1]  (preview of the object's function)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "slider";
    int    UIOrder = 50;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

float ObjectFunctionD
<
    string UIName   = "D Out  [0,1]  (preview of the object's function)";
    string UIGroup  = "Animation Preview (Only for 3ds Max)";
    string UIWidget = "slider";
    int    UIOrder = 51;
    float  UIMin = 0; float UIMax = 1; float UIStep = 0.01;
> = 0.0;

#endif // GLYPHFX_TRANSPARENT_PLASMA_PARAMS_FXH
