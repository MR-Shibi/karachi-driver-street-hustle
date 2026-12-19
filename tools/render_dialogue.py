"""Rebuild the project's original Urdu lines from an offline eSpeak NG tool.
Usage on Windows: python tools/render_dialogue.py path/to/espeakng_loader
Only the generated audio and caption table are loaded by Godot.
"""
import array
import ctypes as C
import json
import math
from pathlib import Path
import sys
import wave

# The third field is a pronunciation guide for the Hindustani speech engine.
LINES = [
    ["ustaad","Ustad, gaari idhar laga do. Dekhta hoon.","उस्ताद, गाड़ी इधर लगा दो। देखता हूँ।","hi+m3",156,37,57],
    ["plug","Ustad, plug short hai. Abhi theek karta hoon.","उस्ताद, प्लग शॉर्ट है। अभी ठीक करता हूँ।","hi+m3",156,37,57],
    ["bonnet","Ustad, bonnet naya lagega.","उस्ताद, बॉनेट नया लगेगा।","hi+m3",156,37,57],
    ["boss","Boss, yeh cheez toh kharaab hai!","बॉस, ये चीज़ तो ख़राब है!","hi+m3",156,37,57],
    ["bumper","Boss, peechhay ka bumper dab gaya hai.","बॉस, पीछे का बम्पर दब गया है।","hi+m3",156,37,57],
    ["check","Ustad, plug bhi check kar liya. Sab fit hai!","उस्ताद, प्लग भी चेक कर लिया। सब फ़िट है!","hi+m3",156,37,57],
    ["fixed","Lo boss, gaari fit hai. Aaraam se jaana!","लो बॉस, गाड़ी फ़िट है। आराम से जाना!","hi+m3",156,37,57],
    ["side","Boss, darwaazay pe dent hai. Nikaal doon?","बॉस, दरवाज़े पे डेंट है। निकाल दूँ?","hi+m3",156,37,57],
    ["welcome","Assalam-o-alaikum! Aaiye janab, khush aamdeed.","अस्सलामु अलैकुम! आइए जनाब, ख़ुश आमदीद।","hi+m1",151,46,48],
    ["features","Ji, is sedan ke brakes aur pickup behtar hain.","जी, इस सिडैन के ब्रेक्स और पिक अप बेहतर हैं।","hi+m1",151,46,48],
    ["comfort","Ji, is gaari mein Comfort ki rides bhi milengi.","जी, इस गाड़ी में कम्फ़र्ट की राइड्स भी मिलेंगी।","hi+f3",153,50,51],
    ["price","Janab, is ki qeemat ek hazaar pachaas credits hai.","जनाब, इस की क़ीमत एक हज़ार पचास क्रेडिट्स है।","hi+f3",153,50,51],
    ["short","Koi baat nahin janab, aap phir tashreef laaiye.","कोई बात नहीं जनाब, आप फिर तशरीफ़ लाइए।","hi+f3",153,50,51],
    ["sold","Mubarak ho! Aap ki gaari Gul Garage mein hai.","मुबारक हो! आप की गाड़ी गुल गैराज में है।","hi+m1",151,46,48],
    ["owned","Ji, aap ki sedan Gul Garage mein tayyar hai.","जी, आप की सिडैन गुल गैराज में तैयार है।","hi+f3",153,50,51],
    ["hatch","Ji, chhoti gaari tang galiyon mein aasaan hai.","जी, छोटी गाड़ी तंग गलियों में आसान है।","hi+m1",151,46,48],
    ["panic","Aah! Brake!","आह! ब्रेक!","hi+f4",218,75,92],
    ["alarm","Aray! Ruko!","अरे! रुको!","hi+f4",218,75,92],
    ["help","Bachao!","बचाओ!","hi+f4",218,75,92],
    ["hit","Aah! Bhai, lagi hai!","आह! भाई, लगी है!","hi+m4",176,66,83],
    ["ouch","Aah! Kya kar diya yaar!","आह! क्या कर दिया यार!","hi+m4",176,66,83],
    ["pain","Aah! Meri taang!","आह! मेरी टाँग!","hi+m4",176,66,83],
    ["avoid","Abay, dekh ke chala!","अबे, देख के चला!","hi+f3",187,56,78],
    ["close","Bhai, baal baal bacha!","भाई, बाल बाल बचा!","hi+m4",191,61,78],
    ["slow","Aray bhai, aahista chalao!","अरे भाई, आहिस्ता चलाओ!","hi+m2",179,51,78],
    ["warn","Oye! Dekh ke chalao!","ओए! देख के चलाओ!","hi+m3",183,56,78],
    ["care","Aray bhai, sambhal ke!","अरे भाई, सँभल के!","hi+f3",187,61,78],
    ["brake","Oye! Brake lagao!","ओए! ब्रेक लगाओ!","hi+m4",191,51,78],
    ["what","Aray! Kya kar rahe ho?","अरे! क्या कर रहे हो?","hi+m2",179,56,78],
    ["road","Abay yaar! Road tumhare baap ki hai?","अबे यार! रोड तुम्हारे बाप की है?","hi+m3",183,61,78],
    ["outside","Oye! Bahar aao, baat karo!","ओए! बाहर आओ, बात करो!","hi+f3",187,51,78],
    ["plane","Bhai, gaari chala rahe ho ya jahaz?","भाई, गाड़ी चला रहे हो या जहाज़?","hi+m4",191,56,78],
    ["problem","Kya masla hai, bhai? Aaram se chalao!","क्या मसला है भाई? आराम से चलाओ!","hi+m2",179,61,78],
    ["stop","Abay! Brake bhi laga liya karo!","अबे! ब्रेक भी लगा लिया करो!","hi+m3",183,51,78],
    ["lift","Aray bhai, inko uthao!","अरे भाई, इनको उठाओ!","hi+f3",187,56,78],
    ["watch","Abay, banda nazar nahin aaya?","अबे, बंदा नज़र नहीं आया?","hi+m4",191,61,78],
    ["demo","Shoaib, kal demo hai! Kisi aur se bhi game khelwa lena.","शोएब, कल डेमो है! किसी और से भी गेम खेलवा लेना।","hi+m2",164,51,61],
    ["campus","Shoaib bhai, campus ke gate tak. Aap bhi games banaate hain?","शोएब भाई, कैम्पस के गेट तक। आप भी गेम्स बनाते हैं?","hi+f3",160,52,56],
    ["again","Shoaib, ek aur round! Iss dafa bike ko raasta doon ga.","शोएब, एक और राउंड! इस दफ़ा बाइक को रास्ता दूँगा।","hi+m1",158,47,53],
    ["chai","Shoaib! Chai pi ke jaana!","शोएब! चाय पी के जाना!","hi+m3",162,46,58],
    ["wake","Shoaib! Uth jao. Aaj campus mein game dikhani hai!","शोएब! उठ जाओ। आज कैम्पस में गेम दिखानी है।","hi+m2",169,46,61],
    ["reply","Achha yaar, theek hai. Dekhte hain!","अच्छा यार, ठीक है। देखते हैं!","hi+m1",150,39,43],
    ["salaam","Assalamualaikum, Mama!","अस्सलामु अलैकुम, मामा!","hi+m1",147,40,45],
    ["answer","Wa alaikum assalam, beta. Kya haal hai?","व अलैकुम अस्सलाम, बेटा। क्या हाल है?","hi+f3",146,46,53],
    ["fine","Alhamdulillah, theek hoon. Aap bolain?","अल्हम्दुलिल्लाह, ठीक हूँ। आप बोलें?","hi+m1",150,41,42],
    ["milk","Beta, waapsi pe bakery se doodh le aana.","बेटा, वापसी पे बेकरी से दूध ले आना।","hi+f3",147,45,55],
    ["sure","Ji Mama, le aaunga. Allah hafiz!","जी मामा, ले आऊँगा। अल्लाह हाफ़िज़!","hi+m1",153,42,48],
    ["thanks","Shukriya beta! Chai banati hoon.","शुक्रिया बेटा! चाय बनाती हूँ।","hi+f3",151,46,54],
    ["rider1","Bhai, lagi hai! Bike toh uthwa do!","भाई, लगी है! बाइक तो उठवा दो!","hi+m2",175,64,69],
    ["rider2","Aray, meri bike! Dekh ke chalao yaar!","अरे, मेरी बाइक! देख के चलाओ यार!","hi+m3",182,56,72],
    ["rider3","Bhai, brake nahi hai kya?","भाई, ब्रेक नहीं है क्या?","hi+m4",182,59,78],
    ["pass1","O bhai, itni bhi kya jaldi hai?","ओ भाई, इतनी भी क्या जल्दी है?","hi+m4",177,54,66],
    ["pass2","Ustaad, zara faasla rakho!","उस्ताद, ज़रा फ़ासला रखो!","hi+m1",163,46,64],
    ["pass3","Aray bhai, indicator toh do!","अरे भाई, इंडिकेटर तो दो!","hi+m3",178,54,68],
    ["pass4","Bhai, aagay bhi traffic hai!","भाई, आगे भी ट्रैफ़िक है!","hi+m2",178,49,61],
    ["swerve","Bach gaya yaar! Side do!","बच गया यार! साइड दो!","hi+m3",178,68,76],
    ["hurry1","Aray bhai, jaldi niklo!","अरे भाई, जल्दी निकलो!","hi+m3",184,52,60],
    ["hurry2","Ustaad, aagay jagah hai! Niklo!","उस्ताद, आगे जगह है! निकलो!","hi+m1",178,47,65],
    ["hurry3","Bhai jaan, side do! Der ho rahi hai!","भाई जान, साइड दो! देर हो रही है!","hi+m4",185,55,58],
    ["demand","Assalamualaikum bhai, ek litre doodh dena.","अस्सलामु अलैकुम भाई, एक लीटर दूध देना।","hi+m1",156,43,51],
    ["dairy","Walaikum assalam, Shoaib! Yeh lo, tees credit.","वालेकुम अस्सलाम, शोएब! ये लो, तीस क्रेडिट।","hi+m3",162,50,59],
    ["retail","Bhai, yeh wala de dein.","भाई, ये वाला दे दें।","hi+m1",159,43,49],
    ["quote","Ji bilkul, yeh lijiye.","जी बिल्कुल, ये लीजिये।","hi+m3",163,51,53],
    ["cash","Yeh lein bhai, shukriya!","ये लें भाई, शुक्रिया!","hi+m1",162,43,53],
    ["unpaid","Bhai, paise kam hain. Baad mein aa jaana.","भाई, पैसे कम हैं। बाद में आ जाना।","hi+m3",162,50,56],
    ["brought","Mama, doodh le aaya!","मामा, दूध ले आया!","hi+m1",156,43,52],
]


def render(folder):
    root = Path(__file__).resolve().parents[1]
    out = root / "assets" / "voice"
    out.mkdir(exist_ok=True)
    lib = C.CDLL(str(folder / "espeak-ng.dll"))
    hz = lib.espeak_Initialize(2, 0, str(folder / "espeak-ng-data").encode(), 0)
    if hz <= 0:
        raise RuntimeError("eSpeak NG data missing")
    samples = array.array('h')

    @C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_int, C.c_void_p)
    def capture(buf, count, _events):
        if buf and count:
            samples.frombytes(C.string_at(buf, count * 2))
        return 0

    lib.espeak_SetSynthCallback(capture)
    captions = ['extends RefCounted', '## Generated by tools/render_dialogue.py', 'const LINES={']
    for key, caption, pronunciation, variant, tempo, pitch, spread in LINES:
        del samples[:]
        if lib.espeak_SetVoiceByName(variant.encode()):
            raise ValueError(variant)
        for parameter, value in enumerate([tempo, 100, pitch, spread], 1):
            if lib.espeak_SetParameter(parameter, value, 0):
                raise ValueError(parameter)
        words = pronunciation.encode('utf-8')
        if lib.espeak_Synth(words, len(words)+1, 0, 1, 0, 1, None, None):
            raise RuntimeError(key)
        start = max(0, next(i for i, v in enumerate(samples) if abs(v)>85)-240)
        end = len(samples) - next(i for i, v in enumerate(reversed(samples)) if abs(v)>85)+520
        audio = samples[start:end]
        peak = max(map(abs,audio))
        if len(audio) < hz*.22 or peak<450:
            raise ValueError(key)
        # Gentle peak compression, including the quiet consonants.
        for i, value in enumerate(audio):
            env = min(1, i/120, (len(audio)-i-1)/165)
            audio[i] = int(30600 * env * math.tanh(2.05 * value / peak))
        if len(sys.argv)>2 and key not in sys.argv[2:]:
            line = json.dumps(caption, ensure_ascii=False)
            captions.append(f'\t"{key}":[{line},preload("res://assets/voice/{key}.wav")],')
            continue
        with wave.open(str(out / (key+'.wav')), 'wb') as wavefile:
            wavefile.setparams((1, 2, hz, 0, 'NONE', 'NONE'))
            wavefile.writeframes(audio.tobytes())
        print(key, len(audio)/hz, max(map(abs, audio)))
        line = json.dumps(caption, ensure_ascii=False)
        captions.append(f'\t"{key}":[{line},preload("res://assets/voice/{key}.wav")],')
    captions.append('}')
    (root / 'scripts' / 'voices.gd').write_text('\n'.join(captions)+'\n', encoding='utf8')
    lib.espeak_Terminate()


if __name__ == '__main__':
    render(Path(sys.argv[1]).resolve())
