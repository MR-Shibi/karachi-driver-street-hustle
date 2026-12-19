extends RefCounted
## Entirely on-device. Only the current voice spelling is held in memory.
const ALIASES={
	"mohamed":"muhammad","mohammad":"muhammad","muhammed":"muhammad","mohammed":"muhammad",
	"ahmad":"ahmed","shoaib":"shoaib","shoeb":"shoaib","shoaibkhan":"shoaib-khan",
	"umar":"omer","omar":"omer","hasan":"hassan","husain":"hussain","amir":"aamir",
	"yusuf":"yousuf","sheikh":"shaikh","ayesha":"ayesha","rahman":"rehman","zein":"zain",
	"شعیب":"shoaib","علی":"ali","محمد":"muhammad","خان":"khan","احمد":"ahmed",
	"زارا":"zara","فاطمہ":"fatima","عائشہ":"ayesha","حسن":"hassan","حسین":"hussain",
	"سارہ":"sara","سارا":"sara","مریم":"maryam","عبداللہ":"abdullah","حمزہ":"hamza",
	"بلال":"bilal","نور":"noor","عمر":"omer","عثمان":"usman","زینب":"zainab","زین":"zain"
}
const LETTERS={
	"آ":"a","ا":"a","ب":"b","پ":"p","ت":"t","ٹ":"t","ث":"s","ج":"j","چ":"ch","ح":"h",
	"خ":"kh","د":"d","ڈ":"d","ذ":"z","ر":"r","ڑ":"r","ز":"z","ژ":"j","س":"s","ش":"sh",
	"ص":"s","ض":"z","ط":"t","ظ":"z","ع":"a","غ":"gh","ف":"f","ق":"k","ک":"k","گ":"g",
	"ل":"l","م":"m","ن":"n","ں":"n","و":"o","ؤ":"o","ہ":"h","ھ":"h","ئ":"i","ی":"i","ے":"e",
	"á":"a","à":"a","ä":"a","â":"a","é":"e","è":"e","ê":"e","í":"i","î":"i","ï":"i",
	"ö":"o","ó":"o","ô":"o","ú":"u","ü":"u","ñ":"n","ç":"s","ş":"sh","ğ":"g"
}
# Voice bank, relative pitch and edit point in the uncompressed dialogue.
const CUES={
	"answer":["M",1.,1.05],"campus":["M",1.065,0.],"dairy":["A",.968,1.35],
	"wake":["A",1.,0.],"demo":["A",1.,0.],"again":["A",1.,0.],"chai":["A",.93,0.],
	"sold":["A",.91,0.],"fixed":["A",.885,0.]
}
var bank=PackedByteArray()
var start=0
var index={}
var levels=PackedFloat32Array()
var current=""
var cache={}

func load_bank():
	if not bank.is_empty():
		return
	bank=FileAccess.get_file_as_bytes("res://assets/voice/names.bin")
	if bank.size()<4:
		return
	start=4+bank.decode_u32(0)
	index=JSON.parse_string(bank.slice(4,start).get_string_from_utf8())
	for byte in 256:
		var n=byte if byte<128 else byte-256
		levels.append(signf(n)*32767.*(pow(256.,absf(n)/127.)-1.)/255.)

func words(spelling):
	var result=PackedStringArray()
	for word in spelling.to_lower().replace("-"," ").replace("."," ").split(" ",false):
		var roman=""
		for ch in ALIASES.get(word,word):
			roman+=LETTERS.get(ch,ch if ch in "abcdefghijklmnopqrstuvwxyz" else "")
		if roman!="":
			result.append(ALIASES.get(roman,roman))
	return result

func cuts(word,role):
	if index.has(role+word):
		return [role+word]
	var result=[]
	var s=word.replace("w","v").replace("q","k").replace("x","ks").replace("ee","i").replace("oo","u").replace("aa","a").replace("ai","e")
	while s!="":
		var onset=""
		if s[0] not in "aeiou":
			onset=s.left(2) if s.length()>1 and index.has(role+":"+s.left(2)) else s[0]
			s=s.substr(onset.length())
		if s!="" and s[0] in "aeiou":
			result.append(role+"+"+onset+s[0])
			s=s.substr(1)
		else:
			result.append(role+":"+onset)
	return result

func append_cut(out,key,rate):
	var offset=start+int(index[key][0])
	var count=int(index[key][1])
	var base=out.size()
	var length=int((count-1)*2/rate)
	out.resize(base+length*2)
	for i in length:
		var t=i*rate*.5
		var j=offset+int(t)
		var sample=lerpf(levels[bank[j]],levels[bank[j+1]],t-int(t))
		out.encode_s16(base+i*2,roundi(sample))

func compose(key,spelling,original):
	if key not in CUES or spelling=="":
		return original
	if spelling!=current:
		cache.clear()
		current=spelling
	if cache.has(key):
		return cache[key]
	load_bank()
	var parts=words(spelling)
	if index.is_empty() or parts.is_empty():
		return original
	var cue=CUES[key]
	var full="-".join(parts)
	if index.has(cue[0]+full):
		parts=PackedStringArray([full])
	var at=roundi(cue[2]*24000)*2
	var base=original.data
	var out=base.slice(0,at)
	if at:
		out.resize(at+1920)
	for part in parts:
		for unit in cuts(part,cue[0]):
			append_cut(out,unit,cue[1])
		out.resize(out.size()+2400)
	out.append_array(base.slice(at))
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=24000
	clip.data=out
	cache[key]=clip
	return clip
