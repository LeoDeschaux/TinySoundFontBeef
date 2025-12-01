using System;
using TinySoundFontBeef;
using static TinySoundFontBeef.TinySoundFontBeef;

namespace example;

class Program
{
	public static int Main(String[] args)
	{
		tml_message* msg = tml_load_filename("D:/Software/Beef/BeefLibs/TinySoundFontBeef/res/scale.mid");
		float time = 0.0f;

		while (msg != null) {
			if(msg.type == TMLMessageType.TML_NOTE_ON && (int)msg.velocity > 0)
				Console.WriteLine(scope $"{(int)msg.key}:{(int)msg.velocity}");
	        msg = msg.next;
		}

		while(true){}
	}

	private static void TestSoundFont()
	{
		//tsf* TinySoundFont = tsf_load_filename("res/default.sf2");
		tsf* TinySoundFont = tsf_load_filename("D:/Software/Beef/BeefLibs/TinySoundFontBeef/res/default.sf2");
		tsf_set_output(TinySoundFont, TSFOutputMode.TSF_MONO, 44100, 0); //sample rate
		tsf_note_on(TinySoundFont, 0, 60, 1.0f); //preset 0, middle C
		int16* HalfSecond = new int16[22050]*; //synthesize 0.5 seconds
		tsf_render_short(TinySoundFont, HalfSecond, 22050, 0);
	}
}