# Membuat data awal (assets/data/seed.json untuk mode demo dan supabase/seed.sql)
import json, re, sys
src = json.load(open(sys.argv[1]))['out']
def slug(s): return re.sub(r'[^a-z0-9]+', '_', s.lower()).strip('_')
def rp(s): return int(re.sub(r'\D', '', s))
def num(s): return float(s.replace(',', '.'))

stores = [
  dict(id='toko-zaki', nama='Butik Zaki', lokasi='Trusmi, Cirebon', avatar='avatar_1056_5230', jarak_km=2.1,
       deskripsi='Usaha batik tulis keluarga yang bekerja sama dengan pengrajin Madura dan Cirebon.'),
  dict(id='toko-lasem', nama='Batik Lasem Lestari', lokasi='Lasem, Rembang', avatar='avatar_172_759', jarak_km=4.6,
       deskripsi='Pembatik tulis Lasem generasi ketiga dengan warna merah, biru, dan hijau khas pesisir.'),
  dict(id='toko-madura', nama='Rumah Batik Madura', lokasi='Bangkalan, Madura', avatar='avatar_1056_5231', jarak_km=7.8,
       deskripsi='Kain dan pakaian batik Madura bermotif tegas dengan warna cerah.'),
]
store_of = {9:'toko-lasem',10:'toko-lasem',12:'toko-lasem',11:'toko-madura',13:'toko-madura',14:'toko-madura'}
modal = {1:231,2:252,3:186,4:210,5:270,6:299,7:165,8:111,9:207,10:249,11:293,12:219,13:204,14:237}
stok = {1:12,2:3,3:20,4:8,5:5,7:0,8:15,9:5,10:5,11:26,12:5,13:5,14:5}
ukuran = {2:{'S':1,'M':1,'L':1,'XL':0}, 11:{'S':6,'M':7,'L':7,'XL':6}, 14:{'S':1,'M':2,'L':1,'XL':1}}
kat = {1:'kain',3:'kain',4:'kain',9:'kain',10:'kain',12:'kain',13:'kain',5:'pakaian',2:'pakaian',11:'pakaian',14:'pakaian',7:'aksesori',8:'aksesori'}
fav = {1,2,8}
products, reviews = [], []
for k, o in sorted(src.items(), key=lambda x: int(x[0])):
  i = int(k)
  if i == 6: continue  # Dress Batik Hitam Putih tidak dijual (sesuai prototipe)
  n = o['nama']; s = slug(n)
  m = re.search(r'(\d+) ulasan\s*·\s*(\d+) terjual', o['infoUlasan'])
  products.append(dict(
    id=f'prd-{i:02d}', store_id=store_of.get(i, 'toko-zaki'), nama=n, kategori=kat[i],
    harga=rp(o['harga']), modal=modal[i]*1000, meta=o['meta'].replace('  ', ' '),
    deskripsi=o['deskripsi'], stok=stok[i], stok_ukuran=ukuran.get(i, {}),
    gambar=[f'{s}_1', f'{s}_2', f'{s}_3'], rating=num(o['nilai']),
    jumlah_ulasan=int(m.group(1)), terjual=int(m.group(2)), favorit_toko=i in fav))
  for j in (1, 2):
    reviews.append(dict(id=f'ul-{i:02d}-{j}', product_id=f'prd-{i:02d}', nama=o[f'u{j}nama'],
      bintang=5 if j == 1 else 4, teks=o[f'u{j}teks'], varian=o[f'u{j}varian'], waktu=o[f'u{j}waktu']))
topics = [
  dict(id='frm-1', nama='Ayu Sekar', peran='Pengrajin, Pekalongan', kategori='Pemasaran',
       judul='Cara foto kain batik pakai HP agar warnanya tidak pucat?', isi='Hasil foto saya lebih terang dari kain aslinya.'),
  dict(id='frm-2', nama='Budi Prasetya', peran='Penjahit, Solo', kategori='Produksi',
       judul='Lebih untung jual kain atau dijahit jadi kemeja dulu?', isi='Modal saya terbatas, bingung mau fokus jual kain lembaran atau kemeja jadi.'),
  dict(id='frm-3', nama='Dewi Rahayu', peran='Pembatik, Lasem', kategori='Keuangan',
       judul='Pengalaman mengajukan KUR pertama kali', isi='Baru saja mengajukan KUR di bank penyalur. Mau berbagi prosesnya di sini.'),
]
replies = [
  dict(id='blz-1', topic_id='frm-1', nama='Budi Prasetya', isi='Foto dekat jendela siang hari tanpa lampu kilat. Taruh kertas putih sebagai pembanding.'),
  dict(id='blz-2', topic_id='frm-1', nama='Dewi Rahayu', isi='Tulis juga di deskripsi bahwa warna bisa sedikit berbeda.'),
  dict(id='blz-3', topic_id='frm-2', nama='Ayu Sekar', isi='Kain lebih cepat laku. Kemeja untungnya lebih besar, tapi perlu stok banyak ukuran. Coba sistem pesan dulu.'),
  dict(id='blz-4', topic_id='frm-2', nama='Dewi Rahayu', isi='Saya mulai dari kain, lalu jahit kemeja hanya untuk motif yang paling laris.'),
  dict(id='blz-5', topic_id='frm-3', nama='Budi Prasetya', isi='Berapa lama sampai dananya cair, Kak? Dokumen apa yang paling ditanya?'),
  dict(id='blz-6', topic_id='frm-3', nama='Ayu Sekar', isi='Siapkan catatan keuangan yang rapi. Petugas bank biasanya menanyakan omzet bulanan.'),
]
seed = dict(stores=stores, products=products, reviews=reviews, forum_topics=topics, forum_replies=replies)
json.dump(seed, open('assets/data/seed.json', 'w'), ensure_ascii=False, indent=1)

def q(v):
  if isinstance(v, bool): return 'true' if v else 'false'
  if isinstance(v, (int, float)): return str(v)
  if isinstance(v, dict): return "'" + json.dumps(v, ensure_ascii=False).replace("'", "''") + "'::jsonb"
  if isinstance(v, list): return 'array[' + ','.join(q(x) for x in v) + ']::text[]' if v else "'{}'::text[]"
  return "'" + str(v).replace("'", "''") + "'"
out = ['-- Data awal BatikKita (dibuat otomatis dari desain Figma). Jalankan setelah schema.sql.']
def ins(table, rows, cols):
  for r in rows:
    out.append(f"insert into public.{table} ({','.join(cols)}) values ({','.join(q(r[c]) for c in cols)}) on conflict (id) do nothing;")
ins('stores', stores, ['id','nama','lokasi','deskripsi','avatar','jarak_km'])
ins('products', products, ['id','store_id','nama','kategori','harga','modal','meta','deskripsi','stok','stok_ukuran','gambar','rating','jumlah_ulasan','terjual','favorit_toko'])
ins('reviews', reviews, ['id','product_id','nama','bintang','teks','varian'])
ins('forum_topics', topics, ['id','nama','peran','kategori','judul','isi'])
ins('forum_replies', replies, ['id','topic_id','nama','isi'])
open('supabase/seed.sql', 'w').write('\n'.join(out) + '\n')
print(len(products), 'produk,', len(reviews), 'ulasan')
