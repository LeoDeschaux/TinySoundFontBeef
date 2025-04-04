using System;
namespace TinySoundFontBeef;

public static class TinySoundFontBeef
{
	typealias TSF_BOOL = System.Interop.c_uchar;

	typealias tsf_fourcc = System.Interop.c_char[4];
	typealias tsf_s8 = System.Interop.c_char;
	typealias tsf_u8 = System.Interop.c_uchar;
	typealias tsf_u16 = System.Interop.c_ushort;
	typealias tsf_s16 = System.Interop.c_short;
	typealias tsf_u32 = System.Interop.c_uint;
	typealias tsf_char20 = System.Interop.c_char[20];

	[CRepr]
	public enum TSFOutputMode
	{
		// Two channels with single left/right samples one after another
		TSF_STEREO_INTERLEAVED,
		// Two channels with all samples for the left channel first then right
		TSF_STEREO_UNWEAVED,
		// A single channel (stereo instruments are mixed into center)
		TSF_MONO
	};

	[CRepr] struct tsf_riffchunk { tsf_fourcc id; tsf_u32 size; };
	[CRepr] struct tsf_envelope { float delay, attack, hold, decay, sustain, release, keynumToHold, keynumToDecay; };
	[CRepr] struct tsf_voice_envelope { System.Interop.c_uchar segment, segmentIsExponential = 1, isAmpEnv = 1; System.Interop.c_short midiVelocity; float level, slope; int samplesUntilNextSegment; tsf_envelope parameters; };
	[CRepr] struct tsf_voice_lowpass { double QInv, a0, a1, b1, b2, z1, z2; TSF_BOOL active; };
	[CRepr] struct tsf_voice_lfo { int samplesUntil; float level, delta; };

	[CRepr]
	struct tsf_region
	{
		int loop_mode;
		System.Interop.c_uint sample_rate;
		System.Interop.c_uchar lokey, hikey, lovel, hivel;
		System.Interop.c_uint group, offset, end, loop_start, loop_end;
		int transpose, tune, pitch_keycenter, pitch_keytrack;
		float attenuation, pan;
		tsf_envelope ampenv, modenv;
		int initialFilterQ, initialFilterFc;
		int modEnvToPitch, modEnvToFilterFc, modLfoToFilterFc, modLfoToVolume;
		float delayModLFO;
		int freqModLFO, modLfoToPitch;
		float delayVibLFO;
		int freqVibLFO, vibLfoToPitch;
	};

	[CRepr]
	struct tsf_preset
	{
		tsf_char20 presetName;
		tsf_u16 preset, bank;
		tsf_region* regions;
		int regionNum;
	};

	[CRepr]
	struct tsf_voice
	{
		int playingPreset, playingKey, playingChannel, heldSustain;
		tsf_region* region;
		double pitchInputTimecents, pitchOutputFactor;
		double sourceSamplePosition;
		float  noteGainDB, panFactorLeft, panFactorRight;
		System.Interop.c_uint playIndex, loopStart, loopEnd;
		tsf_voice_envelope ampenv, modenv;
		tsf_voice_lowpass lowpass;
		tsf_voice_lfo modlfo, viblfo;
	};

	[CRepr]
	struct tsf_channel
	{
		System.Interop.c_ushort presetIndex, bank, pitchWheel, midiPan, midiVolume, midiExpression, midiRPN, midiData = 14, sustain = 1;
		float panOffset, gainDB, pitchRange, tuning;
	};

	[CRepr]
	struct tsf_channels
	{
		//void (*setupVoice)(tsf* f, tsf_voice* voice);

		public function void*(tsf* f, tsf_voice* voice) setupVoice;

		int channelNum, activeChannel;
		tsf_channel[1] channels;
	};

	[CRepr]
	public struct tsf
	{
		tsf_preset* presets;
		float* fontSamples;
		tsf_voice* voices;
		tsf_channels* channels;

		int presetNum;
		int voiceNum;
		int maxVoiceNum;
		System.Interop.c_uint voicePlayIndex;

		TSFOutputMode outputmode;
		float outSampleRate;
		float globalGainDB;
		int* refCount;
	};

	[CLink]
	public static extern tsf* tsf_load_filename(System.Interop.c_char* filename);

	[CLink]
	public static extern void tsf_set_output(tsf* f, TSFOutputMode outputmode, int samplerate, float global_gain_db);

	[CLink]
	public static extern int tsf_note_on(tsf* f, int preset_index, int key, float vel);

	[CLink]
	public static extern void tsf_render_short(tsf* f, System.Interop.c_short* buffer, int samples, int flag_mixing);

	[CLink]
	public static extern void tsf_note_off(tsf* f, int preset_index, int key);
}