"""Render two offline speaker banks with Kokoro. Run from the project like render_dialogue.py."""
from pathlib import Path
import json
import sys
import hashlib
import numpy as np
from render_dialogue import ROOT, RATE, CAST, synthesizer, edit

# Roman Urdu performance lexicon. Only stock, fictional examples are rendered.
WORDS = """
shoaib ʃoːˈeːb
shibi ʃˈɪbiː
ali ˈʌliː
khan xˈaːn
zara zˈaːɾaː
muhammad mʊhˈʌmməd
ahmed ˈɛhməd
hassan hˈʌsən
hussain hʊsˈɛːn
abdullah əbdˈʊllaː
ayaan əjˈaːn
ahsan ˈɛhsən
ayesha aːjˈeːʃaː
aisha ˈaːɪʃaː
fatima fˈaːtɪmaː
sana sˈənaː
hina hˈɪnaː
sara sˈaːɾaː
hamza hˈʌmzaː
bilal bɪlˈaːl
daniyal daːnɪjˈaːl
usman ʊsmˈaːn
raza ɾəzˈaː
omer ˈʊməɾ
hira hˈiːɾaː
maryam mˈəɾjəm
imran ɪmɾˈaːn
asad ˈʌsəd
saad sˈaːd
noor nˈuːɾ
iqra ˈɪqɾaː
zain zˈɛːn
saeed səˈiːd
saif sˈɛːf
huzaifa hʊzˈɛːfaː
ismail ɪsmˈaːiːl
areeba əɾˈiːbaː
alina əlˈiːnaː
maha mˈʌhaː
maham mˈaːhəm
amna ˈaːmnaː
aamir ˈaːmɪɾ
hamid hˈaːmɪd
shah ʃˈaː
malik mˈʌlɪk
syed sˈɛːjəd
shaikh ʃˈeːx
farhan fəɾhˈaːn
faizan fɛːzˈaːn
azhar ˈʌzhəɾ
abid ˈaːbɪd
abdul ˈʌbdʊl
rehman ɾɛhmˈaːn
abbas əbbˈaːs
rehan ɾeːhˈaːn
anas ˈʌnəs
asif ˈaːsɪf
shahid ʃˈaːhɪd
waseem ʋəsˈiːm
babar bˈaːbəɾ
azam ˈaːzəm
qasim qˈaːsɪm
atif ˈaːtɪf
mustafa mʊstˈʌfaː
yousuf jˈuːsʊf
hammad həmmˈaːd
talha tˈʌlhaː
fahad fˈʌhəd
faisal fˈɛːsəl
haris hˈaːɾɪs
arsalan əɾsəlˈaːn
salman səlmˈaːn
waqas ʋəqˈaːs
owais əʋˈɛːs
riaz ɾɪjˈaːz
irfan ɪɾfˈaːn
siddiqui sɪddˈiːqiː
mirza mˈɪɾzaː
rida ɾˈɪdaː
mahnoor maːhnˈuːɾ
zainab zˈɛːnəb
khadija xədˈiːɟaː
aiman ˈɛːmən
rabia ɾˈaːbɪjaː
aqsa ˈʌqsaː
nimra nˈɪmɾaː
aafiya ˈaːfɪjaː
hiba hˈɪbaː
dua dˈʊaː
laiba lˈaːɪbaː
hadia hˈaːdɪjaː
mehwish mˈɛhʋɪʃ
zahra zˈɛhɾaː
sidra sˈɪdɾaː
saira sˈaːɪɾaː
ali-khan ˈʌli xˈaːn
zara-khan zˈaːɾaː xˈaːn
shoaib-khan ʃoːˈeːb xˈaːn
muhammad-shoaib mʊhˈʌmməd ʃoːˈeːb
alex ˈʌlɛks
john ɟˈɔːn
james ɟˈeːmz
david ɖˈeːʋɪɖ
sam sˈɛːm
maria məɾˈiːaː
"""
# Syllables for spellings outside the lexicon. A leading colon denotes a coda.
ONSET = dict(zip("b c d f g h j k l m n p r s t v y z sh kh gh th dh bh ph ch".split(),
                 "b k d f ɡ h ɟ k l m n p ɾ s t ʋ j z ʃ x ɡʰ tʰ dʰ bʰ pʰ c".split()))
VOWEL = dict(zip("aeiou","aː eː iː oː uː".split()))

def lexicon():
    items = dict(line.split(" ",1) for line in WORDS.strip().splitlines())
    for k,c in [("", ""), *ONSET.items()]:
        for v,ipa in VOWEL.items():
            items["+"+k+v] = c+"ˈ"+ipa
        if c:
            items[":"+k] = "ˈə"+c
    return items

def render(model, cache):
    cache.mkdir(exist_ok=True, parents=True)
    take = synthesizer(model)
    data = bytearray()
    idx = {}
    for role in ["Mama", "Ahsan"]:
        for key,text in lexicon().items():
            unit = key.startswith(("+",":"))
            pace = 1.24 if unit else 1.08
            path=cache/(hashlib.sha256(str((CAST[role],pace,text)).encode()).hexdigest()+".npy")
            if not path.exists():
                raw = take(role,pace,text+".")
                np.save(path,raw)
            pcm=edit(np.load(path), role,"answer" if role=="Mama" else "wake").astype(float)
            active=np.flatnonzero(abs(pcm)>max(abs(pcm))*.029)
            pcm=pcm[max(0,active[0]-280):active[-1]+430]
            if key.startswith(":"):
                pcm=pcm[-int(RATE*.135):]
            elif unit and len(pcm)>.235*RATE:
                # Shorten the sustained vowel, retaining the original attack.
                pcm=pcm[:int(RATE*.225)]
            fade=min(255,len(pcm)//4)
            pcm[:fade]*=np.linspace(0,1,fade)
            pcm[-fade:]*=np.linspace(1,0,fade)
            # 12 kHz mono with logarithmic quantization. Base dialogue uses a 4.65 kHz filter.
            x=pcm[::2]/32768
            block=np.rint(127*np.sign(x)*np.log1p(255*abs(x))/np.log(256)).astype("i1")
            idx[role[0]+key]=[len(data),len(block)]
            data.extend(block.tobytes())
            if len(idx)%25==0: print(role,len(idx),len(data),flush=True)
    output=ROOT/"assets"/"voice"/"names.bin"
    header=json.dumps(idx,separators=(",",":")).encode()
    output.write_bytes(len(header).to_bytes(4,"little")+header+data)
    print(len(idx),"cuts",output.stat().st_size,"bytes")
if __name__=="__main__":
    render(Path(sys.argv[1]),Path(sys.argv[2]))
