"""Membuat ios/www dari web/: menambah notifikasi dan GPS iPhone. Jalankan: python3 alat/perbarui.py"""
import os,re,shutil
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
h=open('web/index.html').read()
def r(a,b,n=1):
    global h
    assert h.count(a)==n,(h.count(a),a); h=h.replace(a,b)
r('</style></head><body>','body{-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}.ay{-webkit-user-select:text;user-select:text}\n</style></head><body>')
r('.go i{','#jad li{align-items:center}#jad .on .bel{color:#1c1a08}.jm{display:flex;align-items:center;gap:6px}.bel{width:44px;margin:-10px -10px -10px 0;display:grid;place-items:center;color:var(--link)}.bel[aria-pressed=false]{color:var(--dim)}.bel svg{width:21px;height:21px;fill:none;stroke:currentColor;stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round}\n.nt{background:var(--soft);border-radius:16px;padding:8px 18px 12px;margin-top:22px}.nt label{display:flex;justify-content:space-between;align-items:center;min-height:48px;font-weight:600}.nt input{width:26px;height:26px;accent-color:var(--link)}.nt button{color:var(--link);font-weight:600}\n.go i{')
r('<button class="go" id="lanjut"></button>','<div class="nt"><label for="nt">Notifikasi waktu shalat<input id="nt" type="checkbox"></label><p class="sm dim" id="nts" role="status"></p><button id="coba" hidden>Coba notifikasi, muncul dalam 10 detik</button></div>\n<button class="go" id="lanjut"></button>')
# lokasi
i=h.index("const ambilLokasi=");j=h.index("\n",i)
h=h[:i]+"""// ---- jembatan ke fitur iPhone (App/QuranShalatApp.swift)
const tunggu={};let no=0;window.hpJawab=(n,d)=>{tunggu[n]&&tunggu[n](d);delete tunggu[n]};
const hp=(aksi,data={})=>new Promise(ok=>{const n=++no;tunggu[n]=ok;webkit.messageHandlers.hp.postMessage({...data,nomor:n,aksi})}),ambilLokasi=()=>hp('lokasi');"""+h[j:]
r("last:null,gps:null,tanda:[]","last:null,gps:null,nt:false,diam:[],tanda:[]")
r("<span>${l}</span><b>${jam(w[k])}</b></li>`","<span>${l}</span><span class=\"jm\"><b>${jam(w[k])}</b>${st.nt&&k!='imsak'&&k!='sunrise'?`<button class=\"bel\" data-k=\"${k}\" aria-pressed=\"${!st.diam.includes(k)}\" aria-label=\"Notifikasi ${l}\"><svg viewBox=\"0 0 24 24\"><path d=\"M6 16V11a6 6 0 0 1 12 0v5l1.500 2h-15zM10 21h4${st.diam.includes(k)?'M3 3l18 18':''}\"/></svg></button>`:''}</span></li>`")
r("Izinkan akses lokasi, atau pilih kota.","Izinkan di Pengaturan iPhone, atau pilih kota.")
r("const ganti=()=>{save();off=0;nx=null;tick()};","""const ganti=()=>{save();off=0;nx=null;tick();pasang()};
// ---- notifikasi: 12 hari ke depan, dipasang ulang tiap aplikasi dibuka
async function pasang(){
  $('nt').checked=st.nt;$('coba').hidden=!st.nt;
  const daftar=[],c=C[st.kota];
  if(st.nt)for(let o=0;o<12;o++){const w=waktu(o);for(const[k,l]of W5)if(!st.diam.includes(k)&&w[k]>Date.now())daftar.push({kunci:k+'-'+o,judul:'Waktu '+l,isi:`${c.n==GPS?'Di lokasimu':c.n}, pukul ${jam(w[k])} ${ZN[c.z]||''}`.trim(),t:w[k]})}
  const d=await hp('jadwal',{daftar});
  $('nts').textContent=!st.nt?'Aktifkan untuk diingatkan tiap masuk waktu shalat.':d.jumlah?`${d.jumlah} notifikasi terpasang untuk 12 hari ke depan. Buka aplikasi sesekali agar jadwalnya diperpanjang.`:'Belum ada waktu shalat yang dipilih.';
}
$('nt').onchange=async e=>{
  if(e.target.checked&&!(await hp('izin')).ok){e.target.checked=false;$('nts').textContent='Izin ditolak. Buka Pengaturan iPhone, Quran Shalat, lalu izinkan Notifikasi.';return}
  st.nt=e.target.checked;save();jadwal();pasang()};
$('coba').onclick=async()=>{const d=await hp('tes',{judul:'Tes notifikasi',isi:'Notifikasi waktu shalat sudah berfungsi.'});$('nts').textContent=d.ok?'Kunci layar iPhone sekarang dan tunggu 10 detik.':'Tes gagal dipasang.'};
$('jad').onclick=e=>{const b=e.target.closest('.bel');if(!b)return;const i=st.diam.indexOf(b.dataset.k);i<0?st.diam.push(b.dataset.k):st.diam.splice(i,1);save();jadwal();pasang()};""")
i=h.index("// ---- PWA");j=h.index("$('pst').textContent='Di Safari",i);j=h.index("\n",j)
h=h[:i]+"pasang();"+h[j:]
h=re.sub(r'<button class="go" id="pasang".*?</button>\n','',h)
h=re.sub(r'<meta name="theme-color".*?\n(?=<style>)','',h,flags=re.S)
r("setGps();nx=null;tick()}});","setGps();nx=null;tick();pasang()}});")
r("Periksa koneksi lalu buka ulang.","Tutup lalu buka ulang aplikasinya.",2)
W='ios/www/'
open(W+'index.html','w').write(h)
for f in('quran.json','adhan.js','hafs.ttf','mushaf.json','jakarta.woff2'):shutil.copy('web/'+f,W+f)
# nomor versi sw.js ikut isi berkas, supaya HP pengguna mengambil versi baru
import hashlib
d=hashlib.sha256()
for f in sorted(os.listdir('web')):
    if f!='sw.js':d.update(open('web/'+f,'rb').read())
s=open('web/sw.js').read()
open('web/sw.js','w').write(re.sub(r"VERSI='[^']*'","VERSI='"+d.hexdigest()[:10]+"'",s))
