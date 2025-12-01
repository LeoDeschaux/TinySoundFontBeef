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
	[CRepr] struct tsf_voice_envelope { System.Interop.c_uchar segment, segmentIsExponential = 1, isAmpEnv = 1; System.Interop.c_short midiVelocity; float level, slope; System.Interop.c_int samplesUntilNextSegment; tsf_envelope parameters; };
	[CRepr] struct tsf_voice_lowpass { double QInv, a0, a1, b1, b2, z1, z2; TSF_BOOL active; };
	[CRepr] struct tsf_voice_lfo { System.Interop.c_int samplesUntil; float level, delta; };

	[CRepr]
	struct tsf_region
	{
		System.Interop.c_int loop_mode;
		System.Interop.c_uint sample_rate;
		System.Interop.c_uchar lokey, hikey, lovel, hivel;
		System.Interop.c_uint group, offset, end, loop_start, loop_end;
		System.Interop.c_int transpose, tune, pitch_keycenter, pitch_keytrack;
		float attenuation, pan;
		tsf_envelope ampenv, modenv;
		System.Interop.c_int initialFilterQ, initialFilterFc;
		System.Interop.c_int modEnvToPitch, modEnvToFilterFc, modLfoToFilterFc, modLfoToVolume;
		float delayModLFO;
		System.Interop.c_int freqModLFO, modLfoToPitch;
		float delayVibLFO;
		System.Interop.c_int freqVibLFO, vibLfoToPitch;
	};

	[CRepr]
	struct tsf_preset
	{
		tsf_char20 presetName;
		tsf_u16 preset, bank;
		tsf_region* regions;
		System.Interop.c_int regionNum;
	};

	[CRepr]
	struct tsf_voice
	{
		System.Interop.c_int playingPreset, playingKey, playingChannel, heldSustain;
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

		System.Interop.c_int channelNum, activeChannel;
		tsf_channel[1] channels;
	};

	[CRepr]
	public struct tsf
	{
		tsf_preset* presets;
		float* fontSamples;
		tsf_voice* voices;
		tsf_channels* channels;

		System.Interop.c_int presetNum;
		System.Interop.c_int voiceNum;
		System.Interop.c_int maxVoiceNum;
		System.Interop.c_uint voicePlayIndex;

		TSFOutputMode outputmode;
		float outSampleRate;
		float globalGainDB;
		System.Interop.c_int* refCount;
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

	//TODO
	/*
	// Load a SoundFont from a block of memory
	//tsf* tsf_load_memory(const void* buffer, int size);

	// Generic SoundFont loading method using the stream structure above
	TSFDEF tsf* tsf_load(struct tsf_stream* stream);

	// Copy a tsf instance from an existing one, use tsf_close to close it as well.
	// All copied tsf instances and their original instance are linked, and share the underlying soundfont.
	// This allows loading a soundfont only once, but using it for multiple independent playbacks.
	// (This function isn't thread-safe without locking.)
	TSFDEF tsf* tsf_copy(tsf* f);

	// Free the memory related to this tsf instance
	TSFDEF void tsf_close(tsf* f);

	// Stop all playing notes immediately and reset all channel parameters
	TSFDEF void tsf_reset(tsf* f);

	// Returns the preset index from a bank and preset number, or -1 if it does not exist in the loaded SoundFont
	TSFDEF int tsf_get_presetindex(const tsf* f, int bank, int preset_number);

	// Returns the number of presets in the loaded SoundFont
	TSFDEF int tsf_get_presetcount(const tsf* f);

	// Returns the name of a preset index >= 0 and < tsf_get_presetcount()
	TSFDEF const char* tsf_get_presetname(const tsf* f, int preset_index);

	// Returns the name of a preset by bank and preset number
	TSFDEF const char* tsf_bank_get_presetname(const tsf* f, int bank, int preset_number);

	TSFDEF void tsf_set_output(tsf* f, enum TSFOutputMode outputmode, int samplerate, float global_gain_db CPP_DEFAULT0);

	// Set the global gain as a volume factor
	//   global_gain: the desired volume where 1.0 is 100%
	TSFDEF void tsf_set_volume(tsf* f, float global_gain);

	// Set the maximum number of voices to play simultaneously
	// Depending on the soundfond, one note can cause many new voices to be started,
	// so don't keep this number too low or otherwise sounds may not play.
	//   max_voices: maximum number to pre-allocate and set the limit to
	//   (tsf_set_max_voices returns 0 if allocation failed, otherwise 1)
	TSFDEF int tsf_set_max_voices(tsf* f, int max_voices);

	// Start playing a note
	//   preset_index: preset index >= 0 and < tsf_get_presetcount()
	//   key: note value between 0 and 127 (60 being middle C)
	//   vel: velocity as a float between 0.0 (equal to note off) and 1.0 (full)
	//   bank: instrument bank number (alternative to preset_index)
	//   preset_number: preset number (alternative to preset_index)
	//   (tsf_note_on returns 0 if the allocation of a new voice failed, otherwise 1)
	//   (tsf_bank_note_on returns 0 if preset does not exist or allocation failed, otherwise 1)
	TSFDEF int tsf_note_on(tsf* f, int preset_index, int key, float vel);
	TSFDEF int tsf_bank_note_on(tsf* f, int bank, int preset_number, int key, float vel);

	// Stop playing a note
	//   (bank_note_off returns 0 if preset does not exist, otherwise 1)
	TSFDEF void tsf_note_off(tsf* f, int preset_index, int key);
	TSFDEF int  tsf_bank_note_off(tsf* f, int bank, int preset_number, int key);

	// Stop playing all notes (end with sustain and release)
	TSFDEF void tsf_note_off_all(tsf* f);

	// Returns the number of active voices
	TSFDEF int tsf_active_voice_count(tsf* f);

	// Render output samples into a buffer
	// You can either render as signed 16-bit values (tsf_render_short) or
	// as 32-bit float values (tsf_render_float)
	//   buffer: target buffer of size samples * output_channels * sizeof(type)
	//   samples: number of samples to render
	//   flag_mixing: if 0 clear the buffer first, otherwise mix into existing data
	TSFDEF void tsf_render_short(tsf* f, short* buffer, int samples, int flag_mixing CPP_DEFAULT0);
	TSFDEF void tsf_render_float(tsf* f, float* buffer, int samples, int flag_mixing CPP_DEFAULT0);

	TSFDEF int tsf_channel_set_presetindex(tsf* f, int channel, int preset_index);
	TSFDEF int tsf_channel_set_presetnumber(tsf* f, int channel, int preset_number, int flag_mididrums CPP_DEFAULT0);
	TSFDEF int tsf_channel_set_bank(tsf* f, int channel, int bank);
	TSFDEF int tsf_channel_set_bank_preset(tsf* f, int channel, int bank, int preset_number);
	TSFDEF int tsf_channel_set_pan(tsf* f, int channel, float pan);
	TSFDEF int tsf_channel_set_volume(tsf* f, int channel, float volume);
	TSFDEF int tsf_channel_set_pitchwheel(tsf* f, int channel, int pitch_wheel);
	TSFDEF int tsf_channel_set_pitchrange(tsf* f, int channel, float pitch_range);
	TSFDEF int tsf_channel_set_tuning(tsf* f, int channel, float tuning);
	TSFDEF int tsf_channel_set_sustain(tsf* f, int channel, int flag_sustain);

	// Start or stop playing notes on a channel (needs channel preset to be set)
	//   channel: channel number
	//   key: note value between 0 and 127 (60 being middle C)
	//   vel: velocity as a float between 0.0 (equal to note off) and 1.0 (full)
	//   (tsf_channel_note_on returns 0 on allocation failure of new voice, otherwise 1)
	TSFDEF int tsf_channel_note_on(tsf* f, int channel, int key, float vel);
	TSFDEF void tsf_channel_note_off(tsf* f, int channel, int key);
	TSFDEF void tsf_channel_note_off_all(tsf* f, int channel); //end with sustain and release
	TSFDEF void tsf_channel_sounds_off_all(tsf* f, int channel); //end immediately

	// Apply a MIDI control change to the channel (not all controllers are supported!)
	//    (tsf_channel_midi_control returns 0 on allocation failure of new channel, otherwise 1)
	TSFDEF int tsf_channel_midi_control(tsf* f, int channel, int controller, int control_value);

	// Get current values set on the channels
	TSFDEF int tsf_channel_get_preset_index(tsf* f, int channel);
	TSFDEF int tsf_channel_get_preset_bank(tsf* f, int channel);
	TSFDEF int tsf_channel_get_preset_number(tsf* f, int channel);
	TSFDEF float tsf_channel_get_pan(tsf* f, int channel);
	TSFDEF float tsf_channel_get_volume(tsf* f, int channel);
	TSFDEF int tsf_channel_get_pitchwheel(tsf* f, int channel);
	TSFDEF float tsf_channel_get_pitchrange(tsf* f, int channel);
	TSFDEF float tsf_channel_get_tuning(tsf* f, int channel);
	*/

	/*
	[CRepr]
	struct tsf_stream
	{
		// Custom data given to the functions as the first parameter
		void* data;

		// Function pointer will be called to read 'size' bytes into ptr (returns number of read bytes)
		//int (*read)(void* data, void* ptr, unsigned int size);
		public function System.Interop.c_int*(void* data, void* ptr, System.Interop.c_uint size) read;

		// Function pointer will be called to skip ahead over 'count' bytes (returns 1 on success, 0 on error)
		//int (*skip)(void* data, unsigned int count);
		public function System.Interop.c_int*(void* data, System.Interop.c_uint count) skip;
	};
	*/
}