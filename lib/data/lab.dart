import 'dart:math';
import '../models/question_model.dart';

const titles = [
  'Sezgi tuzakları',
  'Dikkat körlüğü',
  'Şempanze testi',
  'Mantık odası',
  'Göz yanılsamaları',
  'Ters köşe',
];
const inks = ['Kırmızı', 'Mavi', 'Yeşil', 'Sarı'];
const letters = ['A', 'B', 'C', 'D'];
Question puzzle(
  Lab lab,
  String id,
  String bias,
  String prompt,
  List<String> choices,
  String explanation, {
  Task task = Task.text,
  int key = 0,
  List<int> data = const [],
}) => Question(
  id: 'lab_$id',
  category: QuestionCategory.values[lab.index],
  lab: lab,
  bias: bias,
  scenario: prompt,
  options: choices,
  correctIndex: key,
  explanation: explanation,
  trapRate: null,
  task: task,
  data: data,
);
final stories = [
  puzzle(
    Lab.intuition,
    'i0',
    'Paralel çalışma',
    'Beş özdeş makinenin her biri beş dakikada bir parça çıkarıyor. Yüzü aynı anda çalışırsa yüz parça kaç dakikada hazır olur?',
    ['5', '20', '100', '1'],
    'Her makineye yine tek parça düşüyor. Bütün makineler aynı anda bitirir.',
  ),
  puzzle(
    Lab.intuition,
    'i1',
    'Üstel büyüme',
    'Her gün kapladığı alanı ikiye katlayan nilüferler 48. gün gölü tamamen kapladı. Gölün tam yarısı ne zaman kaplıydı?',
    ['47. gün', '24. gün', '46. gün', '12. gün'],
    'Takvimi bir gün geri al. Alan her adımda yarıya iner.',
  ),
  puzzle(
    Lab.intuition,
    'i2',
    'Sıra tuzağı',
    'Tek turluk bir koşuda ikinci sıradaki sporcuyu geçtin. O anda kaçıncısın?',
    ['İkinci', 'Birinci', 'Üçüncü', 'Sonuncu'],
    'Geçtiğin kişinin yerini aldın. Lider hâlâ önünde.',
  ),
  puzzle(
    Lab.intuition,
    'i3',
    'Konum yanılgısı',
    'İkinci sıradaki koşucunun hemen arkasındaki kişiyi geçtin. Kimse berabere değilse yeni sıran ne?',
    ['Üçüncü', 'İkinci', 'Dördüncü', 'Birinci'],
    'İkincinin arkasındaki kişi üçüncüdür. Geçtiğin kişi ikinci değildi.',
  ),
  puzzle(
    Lab.intuition,
    'i4',
    'Kalıp yargı',
    'Bir baba ve oğlu kaza geçiriyor. Baba olay yerinde kalırken hastanedeki cerrah çocuğa “Oğlum!” diyor. Çocuğun diğer ebeveyni annesiyse cerrah kim olabilir?',
    ['Annesi', 'Aynı anda oradaki babası', 'Çocuğun kendisi', 'Bu imkânsız'],
    'Meslek adı cinsiyet belirtmez. Cerrahın erkek olduğunu soruya sen eklemiş olabilirsin.',
  ),
  puzzle(
    Lab.intuition,
    'i5',
    'Ön koşul',
    'Karanlık bir kulübede mum, gaz lambası ve şömine var. Elindeki tek kibritle hepsini yakacaksan önce neyi yakarsın?',
    ['Kibriti', 'Mumu', 'Gaz lambasını', 'Şömineyi'],
    'Üç nesne de ateş bekliyor. İlk alev kibritte oluşur.',
  ),
  puzzle(
    Lab.intuition,
    'i6',
    'Çerçeveleme',
    'Aynı denemedeki iki özdeş etiketten birinde “%90 başarı”, diğerinde “%10 başarısızlık” yazıyor. Sonuçlar yalnızca başarı veya başarısızlık ise hangisi daha iyi?',
    ['İkisi eşit', 'İlk etiket', 'İkinci etiket', 'Örneklem sayısı gerekir'],
    'Aynı sonucun kazanç ve kayıp olarak anlatılması hissini değiştirebilir.',
  ),
  puzzle(
    Lab.intuition,
    'i7',
    'Batık maliyet',
    'Filme verdiğin para iade edilmiyor. Kalan bir saati dışarıda geçirmek seni daha mutlu edecek ve ek maliyeti yok. Bundan sonraki keyfini hangi karar artırır?',
    [
      'Şimdi çıkmak',
      'Sonuna kadar kalmak',
      'Bileti tekrar almak',
      'Ücreti düşünmek',
    ],
    'Bilet parası iki durumda da geri gelmez. Kararı değiştirebilen tek şey kalan zamandır.',
  ),
  puzzle(
    Lab.intuition,
    'i8',
    'Göreli hız',
    'Trende aynı yönde, yan yana ve aynı hızda yürüyen iki kişi birbirine göre nasıl hareket eder?',
    [
      'Aralarındaki uzaklık değişmez',
      'Öndeki uzaklaşır',
      'Biri diğerine yaklaşır',
      'Trenin hızına bağlıdır',
    ],
    'Trenin hareketi ikisine de aynı miktarda eklenir.',
  ),
  puzzle(
    Lab.intuition,
    'i9',
    'Ölçek yanılgısı',
    'Bir fotoğrafı enini ve boyunu iki katına çıkararak basıyorsun. Eski baskıdan kaç tanesi yenisinin üzerine boşluksuz sığar?',
    ['Dört', 'İki', 'Üç', 'Sekiz'],
    'Bir sıraya iki fotoğraf girer ve iki sıra oluşur. Tek bir kenara bakmak alanı eksik gösterir.',
  ),
  puzzle(
    Lab.intuition,
    'i10',
    'Seçim yanlılığı',
    'Bir kütüphaneci yalnızca ödünç kitap alanlara soruyor. Hepsi kitap okuyor. Buradan kasabadaki herkesin okuduğu çıkar mı?',
    [
      'Hayır, örneklem seçilmiş',
      'Evet, oybirliği var',
      'Yalnız hafta içi',
      'Kütüphane büyükse evet',
    ],
    'Kitap almayanların görüşü baştan dışarıda kaldı.',
  ),
  puzzle(
    Lab.intuition,
    'i11',
    'Zaman çizgisi',
    'Bir duvar saati iki kez vuruyor. İki vuruş arası bir saniye. Aynı aralıkla üç kez vurduğunda ilk sesten son sese ne kadar geçer?',
    ['İki saniye', 'Üç saniye', 'Bir saniye', 'Dört saniye'],
    'Üç ses arasında iki boşluk vardır. Süreyi sesler değil, aralıklar belirler.',
  ),
  puzzle(
    Lab.attention,
    'a0',
    'İsim körlüğü',
    'Büyük tufan anlatısında Musa gemisine hayvanları aldı. Cümledeki asıl hata nerede?',
    ['Gemiyi yapan Nuh’tu', 'Hayvanlar yüzdü', 'Gemi küçüktü', 'Hata yok'],
    'Tufan ve gemi tanıdık gelince yanlış özel ad kolayca gözden kaçar.',
  ),
  puzzle(
    Lab.attention,
    'a1',
    'Yanlış öncül',
    'Bir horoz çatının tam tepesine yumurtlarsa yumurta hangi yana yuvarlanır?',
    ['Horoz yumurtlamaz', 'Sağa', 'Sola', 'Rüzgâra bağlı'],
    'Yön ararken olayın gerçekleşip gerçekleşemeyeceğini atlamış olabilirsin.',
  ),
  puzzle(
    Lab.attention,
    'a2',
    'Eksik okuma',
    'Bazı aylar 31, bazıları 30 gün çeker. Kaç ayın takviminde 28. gün vardır?',
    ['12', '1', '2', '11'],
    'Soruda ayın 28. günde bitmesi şartı yok. Her ay o güne ulaşır.',
  ),
  puzzle(
    Lab.attention,
    'a3',
    'Kelime tekrarı',
    '“Bu sabah vapura binerken ben ben de seni gördüm.” Tırnak içinde hangi sözcük art arda iki kez geçiyor?',
    ['ben', 'de', 'sabah', 'seni'],
    'Bir kelimeyi ikinci kez görünce gözün onu atlayabilir. “Ben ben” bölümüne dön.',
  ),
  puzzle(
    Lab.attention,
    'a4',
    'Bakış açısı',
    'Sen otobüsün şoförüsün. İlk durakta Eda, sonra Can bindi. Direksiyonda kim var?',
    ['Sen', 'Can', 'Eda', 'Bilinmiyor'],
    'Yeni isimler ilk cümlede verilen rolü gölgeleyebilir.',
  ),
  puzzle(
    Lab.attention,
    'a5',
    'Olumsuzluk',
    '“Kırmızı olmayan kutuyu açma.” Bu kurala göre hangi kutuyu açmana izin var?',
    ['Kırmızı', 'Mavi', 'Sarı', 'Hiçbiri'],
    'Yasak, kırmızı dışındaki kutular için geçerli. Kırmızıyı açmak zorunlu da değil.',
  ),
  puzzle(
    Lab.attention,
    'a6',
    'Sözcük sınırı',
    '“Ada, adaya varınca Ada’ya seslendi.” Noktalama işaretlerini ayırıp ekleri korursan kaç sözcük tam olarak “Ada” biçiminde?',
    ['Bir', 'İki', 'Üç', 'Sıfır'],
    '“Adaya” ve “Ada’ya” ek almış. Yalnız ilk sözcük tam eşleşiyor.',
  ),
  puzzle(
    Lab.attention,
    'a7',
    'Ayrıntı kaçırma',
    '“Sarı zarf mavi çekmecede, yeşil anahtar sarı kutuda.” Anahtarı taşıyan kutu hangi renk?',
    ['Sarı', 'Yeşil', 'Mavi', 'Belirtilmedi'],
    'Yeşil olan anahtar. Zarfın rengi de sarı olduğu için aynı renk iki farklı nesneye bağlanıyor.',
  ),
  puzzle(
    Lab.attention,
    'a8',
    'Gizli varsayım',
    'Bir elektrikli tren kuzeye, rüzgâr güneye gidiyor. Motorun yaktığı kömürün dumanı nereye savrulur?',
    ['Kömür yakmıyor', 'Kuzeye', 'Güneye', 'Yukarı'],
    'Rüzgâr yönü dikkat dağıtıyor. Elektrikli motor kömür yakmaz.',
  ),
  puzzle(
    Lab.attention,
    'a9',
    'Kapsam tuzağı',
    '“Bütün ziyaretçiler şapka takmadı” cümlesi iki türlü anlaşılabilir. Hangisi kesin olarak herkesin şapkasız olduğunu söyler?',
    [
      'Hiçbir ziyaretçi şapka takmadı',
      'Bazıları şapkasızdı',
      'Herkes şapkalı değildi',
      'Bir kişi takmadı',
    ],
    '“Hiçbir” sözcüğü istisnaya yer bırakmaz. Diğerleri şapka takan biriyle de uyumlu olabilir.',
  ),
  puzzle(
    Lab.attention,
    'a10',
    'Harf tarama',
    '“KIRIK KIRMIZI KAPI” ifadesinde kaç tane büyük K harfi var?',
    ['Dört', 'Üç', 'Beş', 'İki'],
    'KIRIK iki K içerir. Diğer iki sözcükte birer tane daha var.',
  ),
  puzzle(
    Lab.attention,
    'a11',
    'Öncelik yanılgısı',
    'Dün “Yarın cuma.” dedim ve doğru söyledim. Bugün hangi gün?',
    ['Cuma', 'Perşembe', 'Cumartesi', 'Çarşamba'],
    'Dünün yarını bugündür. “Yarın” sözcüğünü konuşmanın yapıldığı güne bağla.',
  ),
  puzzle(
    Lab.logic,
    'l0',
    'Etiket tuzağı',
    'Elma, armut ve karışık meyve kutularının üç etiketi de yanlış. Tek meyve çekerek hepsini belirlemek için hangi etiketli kutuyu açarsın?',
    ['Karışık', 'Elma', 'Armut', 'Fark etmez'],
    'Karışık etiketli kutuda tek tür vardır. Onu öğrenince kalan iki yanlış etiketin de yeri zorunlu olur.',
  ),
  puzzle(
    Lab.logic,
    'l1',
    'Çifte tersleme',
    'İki kapıdan biri çıkış. Biri hep yalan söyleyen, diğeri hep doğruyu söyleyen iki bekçiden birine “Diğeri hangi kapıyı çıkış diye gösterir?” diye sordun. Solu gösterdi. Ne yaparsın?',
    ['Sağdan çıkarım', 'Soldan çıkarım', 'İkisi de çıkış', 'Belirlenemez'],
    'Doğrucu yanlış yanıtı aktarır, yalancı doğru yanıtı ters çevirir. İkisi de yanlış kapıyı gösterir.',
  ),
  puzzle(
    Lab.logic,
    'l2',
    'Kumarbaz yanılgısı',
    'Adil bir para art arda altı kez tura geldi. Bağımsız yedinci atışta hangi yüz daha olası?',
    ['İkisi eşit', 'Yazı', 'Tura', 'Önceki seriye bağlı'],
    'Para geçmişi hatırlamaz. Uzun seriyi telafi eden bir kuvvet yok.',
  ),
  puzzle(
    Lab.logic,
    'l3',
    'Monty Hall',
    'Rastgele bir ödül üç kapıdan birinde. Sen seçince yerini bilen sunucu her zaman seçmediğin boş bir kapıyı açıp değişim öneriyor. Hangi strateji daha çok kazandırır?',
    ['Hep değiştir', 'Hep kal', 'İkisi eşit', 'Kapı numarasına bağlı'],
    'İlk seçimin üçte iki olasılıkla yanlıştır. Değiştirmek tam bu durumlarda kazandırır.',
  ),
  puzzle(
    Lab.logic,
    'l4',
    'Ters çıkarım',
    'Bu kulübün tüm üyeleri sarı rozet takıyor. Sarı rozet takan Duru için hangi sonuca varabiliriz?',
    ['Üyeliği belirsiz', 'Kesin üye', 'Kesin üye değil', 'Kulübün başkanı'],
    'Üyelere dair kural başkalarının da aynı rozeti takmasını engellemez.',
  ),
  puzzle(
    Lab.logic,
    'l5',
    'Karşıt örnek',
    'Kartların bir yüzü harf, diğeri sayı. “Sesli harfin arkasında çift sayı var” kuralını sınamak için görünen A, K, 4, 7 kartlarından hangilerini çevirmek şart?',
    ['A ve 7', 'A ve 4', 'K ve 7', 'Yalnız A'],
    'A’nın arkasında tek sayı veya 7’nin arkasında sesli harf kuralı bozar. 4’ün arkasına dair şart yok.',
  ),
  puzzle(
    Lab.logic,
    'l6',
    'Tutarlılık',
    'Bora ve Ela ya hep doğru söyler ya da hep yalan söyler. Bora “İkimiz de yalancıyız” diyor. Kim doğru sözlü?',
    ['Yalnız Ela', 'Yalnız Bora', 'İkisi de', 'Hiçbiri'],
    'Bora doğru söylüyor olamaz. Sözü yanlış olduğuna göre ikisi birden yalancı değildir.',
  ),
  puzzle(
    Lab.logic,
    'l7',
    'Olumsuz kanıt',
    'Kutudaki tek taş ya beyaz ya siyah. “Taş beyazsa zil kesin çalar” kuralı geçerli. Zil çalmadı. Taş ne renk?',
    ['Siyah', 'Beyaz', 'İki renkli', 'Bilinemez'],
    'Beyaz taş zili zorunlu kılardı. Sessizlik beyazı eler.',
  ),
  puzzle(
    Lab.logic,
    'l8',
    'Sıra ilişkisi',
    'Pelin, Oya’dan önce geldi. Deniz de Oya’dan önce geldi. Üçü içinde kim kesinlikle sonuncu?',
    ['Oya', 'Pelin', 'Deniz', 'Bilinemez'],
    'İki ayrı ipucu aynı kişiyi arkaya koyuyor. İlk ikinin kendi aralarındaki sıra önemli değil.',
  ),
  puzzle(
    Lab.logic,
    'l9',
    'Birleşim yanılgısı',
    'Rastgele seçilen birinin hem kemancı hem koşucu olma olasılığı, kemancı olma olasılığından büyük olabilir mi?',
    ['Hayır', 'Evet, sporcuysa', 'Yalnız hafta sonu', 'Yaşına bağlı'],
    'İki özelliği taşıyan herkes zaten kemancılar kümesinde. Ek koşul kümeyi büyütemez.',
  ),
  puzzle(
    Lab.logic,
    'l10',
    'Tek doğru ifade',
    'Ödül A, B veya C kutusunda. “A’da”, “B’de değil”, “A’da değil” ifadelerinden yalnız biri doğru. Ödül nerede?',
    ['B', 'A', 'C', 'Belirlenemez'],
    'İlk ve son sözden tam biri zaten doğru. Ortadaki yanlış olmalı, yani ödül B’de.',
  ),
  puzzle(
    Lab.logic,
    'l11',
    'Gerekli koşul',
    'Bir kilit ancak kart okutulursa açılıyor. Kart okutuldu. Kapının açıldığını kesin söyleyebilir misin?',
    [
      'Hayır, ek koşul olabilir',
      'Evet, kesin açıldı',
      'Kesin kapalı',
      'Kart kesin bozuk',
    ],
    '“Ancak” gerekli bir koşul bildirir. Kartın tek başına yeterli olduğunu bilmiyoruz.',
  ),
  puzzle(
    Lab.mystery,
    'd0',
    'Kadraj yanılgısı',
    'Fotoğrafta bir adam yağmurun altında şemsiyesiz duruyor ama saçının tek teli ıslanmıyor. Başında örtü yok ve yağmur doğrudan başına düşüyorsa hangi ayrıntı bunu açıklar?',
    [
      'Adam tamamen kel',
      'Gözlük takıyor',
      'Ayakkabısı su geçirmez',
      'Rüzgâr yok',
    ],
    'Saçın var olduğunu zihnin ekledi. Islanacak saç teli yoktu.',
  ),
  puzzle(
    Lab.mystery,
    'd1',
    'Rol değişimi',
    'Bir kadın arabasını bir otele kadar eliyle itti ve kira ödeyemeyince oyundan çıktı. Masada zarlar ve tapu kartları olduğuna göre araba neydi?',
    ['Oyun piyonu', 'Çekici', 'Taksi', 'Otel servisi'],
    'Otel ve araba gerçek bir sokağı çağrıştırıyor. Masadaki nesneler bir kutu oyununa ait.',
  ),
  puzzle(
    Lab.mystery,
    'd2',
    'Zaman tuzağı',
    'İki kardeş aynı anne ve babadan aynı gün, aynı doğumda dünyaya geldi ama ikiz değiller. Doğum kaydında üç bebek varsa bunun açıklaması ne?',
    ['Üçüzlerin ikisi', 'Kuzenler', 'Ayrı yıllarda doğdular', 'Biri evlatlık'],
    'İki kardeşten söz edilmesi doğumda yalnızca iki bebek olduğu anlamına gelmiyor.',
  ),
  puzzle(
    Lab.mystery,
    'd3',
    'İz sürme',
    'Karlı bahçede tek sıra ayak izi kapıda bitiyor. Kamera iki kişinin aynı anda çıktığını, birinin ayaklarının hiç yere değmediğini gösteriyor. Ne olmuş olabilir?',
    [
      'Biri diğerini taşımış',
      'Yan yana yürümüşler',
      'İkisi de koşmuş',
      'Biri geri yürümüş',
    ],
    'Yolcu sayısı ile yere basan ayak sayısını eşitlemek yanıltır.',
  ),
  puzzle(
    Lab.mystery,
    'd4',
    'Ölçek değişimi',
    'Bir çocuk yıllardır suyun altında duran bir gemiyi tek eliyle çıkarıyor. Sadece bileğine kadar ıslandığına ve balıklar cama doğru kaçıştığına göre gemi ne olabilir?',
    ['Minyatür gemi', 'Yolcu vapuru', 'Feribot', 'Yük gemisi'],
    'Akvaryum ve bir avuç kum sahnenin ölçeğini değiştirir. Gemi bir süstü.',
  ),
  puzzle(
    Lab.mystery,
    'd5',
    'Eksik bağlam',
    'Kütüphanede onlarca kişi aynı konuşmacıyı dinliyor ama salonda tam sessizlik var. Herkesin kulağında aynı alıcıya bağlı bir cihaz görüyorsun. Ses nasıl ulaşıyor?',
    ['Kulaklıkla', 'Tavan hoparlörüyle', 'Bağırarak', 'Yankıyla'],
    'Dinlemek için sesin odayı doldurması gerekmez. Sinyal kişisel alıcılara gidiyor.',
  ),
  puzzle(
    Lab.mystery,
    'd6',
    'Yön varsayımı',
    'Bir adam otelin onuncu katında düşüyor, fakat yalnızca birkaç santim aşağı iniyor. Görüntüde ayağı odadaki küçük bir yükseltiden kayıyor. Nereye düşmüş?',
    ['Aynı katın zeminine', 'Sokaktaki kaldırıma', 'Bodruma', 'Giriş lobisine'],
    'Kat numarası binadaki konumu bildiriyor. Düşüş mesafesini odadaki yükselti belirliyor.',
  ),
  puzzle(
    Lab.mystery,
    'd7',
    'Nesne sabitliği',
    'Kilitli sıcak bir odada masanın üstünde bir su birikintisi ve ortasında bir yüzük var. Kayıtta yüzük şeffaf katı bir küpün içindeydi, odaya kimse girmedi. Küp neydi?',
    ['Buz', 'Cam', 'Kuvars', 'Akrilik'],
    'Şeffaflık camı çağrıştırır. Oda sıcaklığında suya dönüşen seçenek buz.',
  ),
  puzzle(
    Lab.mystery,
    'd8',
    'Bakış noktası',
    'Bir kişi binaya girerken boyu kapının yarısı kadar görünüyor, sonra kapıdan uzun görünüyor. Sabit kameraya doğru yürüdü ve kapı arkada kaldı. Ne değişti?',
    ['Kameraya uzaklığı', 'Gerçek boyu', 'Kapının eni', 'Kat sayısı'],
    'Yakındaki nesne görüntüde daha çok yer kaplar. Kapı artık aynı uzaklıkta bir cetvel değildir.',
  ),
  puzzle(
    Lab.mystery,
    'd9',
    'Sıralama tuzağı',
    'Bir kadın pastadaki mumları üfledikten sonra alevler kendiliğinden geri geliyor. Videoda kırılan bir bardak da birleşip masaya sıçrıyor. En basit açıklama ne?',
    ['Kayıt tersten oynuyor', 'Mumlar hileli', 'Pencere açık', 'Pasta sıcak'],
    'Hileli mum ilk olayı açıklasa da bardağı açıklamaz. Ters oynatma ikisini de açıklar.',
  ),
  puzzle(
    Lab.mystery,
    'd10',
    'Sözcük çok anlamlılığı',
    'Bir ressam gün batımında köprüyü tek eliyle kaldırıp çantasına koyuyor. Parmaklarında hâlâ ıslak boya varsa köprüden kastı ne olabilir?',
    ['Köprünün resmi', 'Çelik kiriş', 'Asfalt', 'Köprü ayağı'],
    'Bir nesnenin adını onun tasviri için de kullanırız. Islak boya ikinci anlamı açığa çıkarıyor.',
  ),
  puzzle(
    Lab.mystery,
    'd11',
    'Zaman farkı',
    'Bir yolcu pazar sabahı uçağa biniyor ve yerel takvime göre cumartesi iniyor. Saatler doğru, uçuş kısa ve rota Pasifik’teki tarih değiştirme çizgisini geçiyor. Hangi yöne geçti?',
    ['Doğuya', 'Batıya', 'Tam kuzeye', 'Tam güneye'],
    'Tarih değiştirme çizgisini doğuya geçerken yerel takvim bir gün geri alınır. Uçuş süresi yine pozitiftir.',
  ),
];

final drawings = [
  for (int k = 0; k < 4; k++) ...[
    puzzle(
      Lab.space,
      'odd$k',
      'Örüntü tamamlama',
      'Hangi karenin noktası ötekilerden farklı bir köşede?',
      letters,
      'Üç nokta aynı köşede. Çerçeveleri değil, noktaların köşeye uzaklığını izle.',
      task: Task.drawing,
      key: (k + 2) % 4,
      data: [0, k],
    ),
    puzzle(
      Lab.space,
      'turn$k',
      'Zihinsel döndürme',
      'Üstteki oku saat yönünde çeyrek tur çevir. Hangi ok çıkar?',
      letters,
      'Çeyrek tur 90 derecedir. Okun ucunu saat kadranında üç saat ileri taşı.',
      task: Task.drawing,
      key: (k + 1) % 4,
      data: [1, k],
    ),
    puzzle(
      Lab.space,
      'mirror$k',
      'Ayna tuzağı',
      'Üstteki şekli dikey aynada görsen hangi şekil oluşur?',
      letters,
      'Dikey ayna sağ ile solu değiştirir. Noktanın yüksekliği aynı kalır.',
      task: Task.drawing,
      key: k ^ 1,
      data: [2, k],
    ),
  ],
  puzzle(
    Lab.space,
    'length',
    'Müller-Lyer yanılsaması',
    'Ok uçlarını sayma. Hangi yatay çizgi daha uzun?',
    ['İkisi eşit', 'Üstteki', 'Alttaki', 'Ölçülemez'],
    'İki çizgi de aynı noktalarda başlayıp bitiyor. Eğik uçlar görsel sınırları kaydırıyor.',
    task: Task.drawing,
    data: [3, 0],
  ),
  puzzle(
    Lab.space,
    'circle',
    'Bağlam etkisi',
    'Turuncu dairelerden hangisi daha büyük?',
    ['İkisi eşit', 'Soldaki', 'Sağdaki', 'Turuncu daire yok'],
    'Turuncu dairelerin yarıçapları aynı. İri komşular ortadaki daireyi daha küçük gösteriyor.',
    task: Task.drawing,
    data: [4, 0],
  ),
];
final stroop = [
  for (int i = 0; i < 4; i++)
    for (int j = 0; j < 4; j++)
      if (i != j)
        puzzle(
          Lab.reflex,
          'ink$i$j',
          'Stroop etkisi',
          'Kelimenin mürekkep rengini seç.',
          inks,
          'Kelimeyi okumak otomatikleşir. Burada yazan “${inks[i]}”, kullanılan renk ise ${inks[j].toLowerCase()}.',
          task: Task.ink,
          key: j,
          data: [i, j],
        ),
];
Question memory(int count, int seed) {
  final rng = Random(seed);
  final nums = List.generate(count == 5 ? 9 : count, (i) => i + 1)
    ..shuffle(rng);
  final cells = [...nums.take(count), ...List.filled(12 - count, 0)]
    ..shuffle(rng);
  return puzzle(
    Lab.reflex,
    'mem_${count}_$seed',
    'Görsel çalışma belleği',
    'Sayılar kapanınca küçükten büyüğe dokun.',
    ['Doğru sıra', 'Sıra karıştı'],
    'Konumları tek tek ezberlemek yerine noktalar arasında bir yol düşün. Rakamlar kaybolduğunda o yolu izle.',
    task: Task.memory,
    data: cells,
  );
}

final catalog = [...stories, ...drawings, ...stroop];
Question restoreLab(String id) {
  if (id.startsWith('lab_mem_')) {
    final p = id.split('_');
    return memory(int.parse(p[2]), int.parse(p[3]));
  }
  return catalog.singleWhere((q) => q.id == id);
}

enum Trial { memory, ink, ayumu }

List<Question> deck(
  Lab? lab,
  List<String> recent, {
  Trial? trial,
  Random? rng,
}) {
  final r = rng ?? Random();
  final seen = {for (int i = 0; i < recent.length; i++) recent[i]: i};
  List<Question> draw(Lab l, int n) {
    final pool = catalog.where((q) => q.lab == l).toList()..shuffle(r);
    final cost = {for (final q in pool) q: (seen[q.id] ?? -1) + r.nextDouble()};
    pool.sort((a, b) => cost[a]!.compareTo(cost[b]!));
    return pool.take(n).toList();
  }

  final used = <String>{...recent};
  Question flash(int n) {
    Question q;
    do {
      q = memory(n, r.nextInt(1 << 30));
    } while (!used.add(q.id));
    return q;
  }

  if (lab == null) {
    return [
      for (final l in Lab.values) l == Lab.reflex ? flash(7) : draw(l, 1).first,
    ];
  }
  if (lab != Lab.reflex) return draw(lab, 6);
  if (trial == Trial.ink) return draw(lab, 6);
  if (trial == Trial.ayumu) return List.generate(5, (_) => flash(5));
  return [flash(7), flash(8), flash(9)];
}
