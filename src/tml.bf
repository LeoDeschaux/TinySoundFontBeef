using System;
namespace TinySoundFontBeef;

extension TinySoundFontBeef
{
	 
	// Channel message type
	[CRepr]
	public enum TMLMessageType : System.Interop.c_uchar
	{
		TML_NOTE_OFF = 0x80,
		TML_NOTE_ON = 0x90,
		TML_KEY_PRESSURE = 0xA0,
		TML_CONTROL_CHANGE = 0xB0,
		TML_PROGRAM_CHANGE = 0xC0,
		TML_CHANNEL_PRESSURE = 0xD0,
		TML_PITCH_BEND = 0xE0,
		TML_SET_TEMPO = 0x51
	};

	[CRepr]
	public struct tml_message
	{
		// Time of the message in milliseconds
		public System.Interop.c_uint time;

		// Type (see TMLMessageType) and channel number
		//public System.Interop.c_uchar type, channel;
		public TMLMessageType type;
		public System.Interop.c_uchar channel;

		// 2 byte of parameter data based on the type:
		// - key, velocity for TML_NOTE_ON and TML_NOTE_OFF messages
		// - key, key_pressure for TML_KEY_PRESSURE messages
		// - control, control_value for TML_CONTROL_CHANGE messages (see TMLController)
		// - program for TML_PROGRAM_CHANGE messages
		// - channel_pressure for TML_CHANNEL_PRESSURE messages
		// - pitch_bend for TML_PITCH_BEND messages
		[CRepr, Union]
		public struct
		{
			[CRepr]
			public struct {
				[CRepr, Union]
				public struct {
					public System.Interop.c_char key, control, program, channel_pressure; };
				[CRepr, Union]
				public struct { public System.Interop.c_char velocity, key_pressure, control_value; }; };

			[CRepr]
			struct { public System.Interop.c_ushort pitch_bend; };
		};

		// The pointer to the next message in time following this event
		public tml_message* next;
	};

	// Directly load a MIDI file from a .mid file path
	[CLink]
	public static extern tml_message* tml_load_filename(System.Interop.c_char* filename);

	// Load a MIDI file from a block of memory
	[CLink]
	public static extern tml_message* tml_load_filename(void* buffer, System.Interop.c_int size);

	// Get infos about this loaded MIDI file, returns the note count
	// NULL can be passed for any output value pointer if not needed.
	//   used_channels:   Will be set to how many channels play notes
	//                    (i.e. 1 if channel 15 is used but no other)
	//   used_programs:   Will be set to how many different programs are used
	//   total_notes:     Will be set to the total number of note on messages
	//   time_first_note: Will be set to the time of the first note on message
	//   time_length:     Will be set to the total time in milliseconds
	[CLink]
	public static extern System.Interop.c_int tml_get_info(tml_message* first_message, System.Interop.c_int* used_channels, System.Interop.c_int* used_programs, System.Interop.c_int* total_notes, System.Interop.c_uint* time_first_note, System.Interop.c_uint* time_length);

	// Read the tempo (microseconds per quarter note) value from a message with the type TML_SET_TEMPO
	[CLink]
	public static extern System.Interop.c_int tml_get_tempo_value(tml_message* set_tempo_message);

	// Free all the memory of the linked message list (can also call free() manually)
	[CLink]
	public static extern void tml_free(tml_message* f);

	/*
	// Stream structure for the generic loading
	[CRepr]
	struct tml_stream
	{
		// Custom data given to the functions as the first parameter
		void* data;

		// Function pointer will be called to read 'size' bytes into ptr (returns number of read bytes)
		//int (*read)(void* data, void* ptr, unsigned int size);
		public function System.Interop.c_int*(void* data, void* ptr, System.Interop.c_uint size) read;
	};

	// Generic Midi loading method using the stream structure above
	[CLink]
	public static extern tml_message* tml_load(tml_stream* stream);

	// If this library is used together with TinySoundFont, tsf_stream (equivalent to tml_stream) can also be used
	[CLink]
	public static extern tml_message* tml_load_tsf_stream(tsf_stream* stream);
	*/
	
}