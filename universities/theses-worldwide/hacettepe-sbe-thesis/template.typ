#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={
    let value=meta.at(k,default:d)
    if value==none{if d==none{""}else{str(d)}}else{str(value)}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd {"Doktora Tezi"} else {"Yüksek Lisans Tezi"}
  let degree-en=if phd {"Ph. D. Dissertation"} else {"Master’s Thesis"}
  let variant=g("font_choice",d:"serif12")
  let size=if variant.ends-with("11") {11pt} else {12pt}
  let font=if variant.starts-with("sans") {("Arial",) + latin-sans} else {latin-serif}
  let lead=20.7pt - size
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:4cm,right:2cm,y:3cm),numbering:none)
  set text(font:font,lang:"tr",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,justify:true,leading:lead,spacing:36pt)
  let cl(c,sz:12pt,weight:"regular")=block(width:100%,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    align(center,text(size:sz,weight:weight,c))
  })
  let inst()={
    set par(spacing:12.5pt)
    cl([Hacettepe Üniversitesi Sosyal Bilimler Enstitüsü])
    if g("department")!=""{cl(g("department"))}
    if g("discipline")!=""{cl(g("discipline"))}
  }
  {
    set page(margin:(x:3cm,y:2cm))
    v(42pt)
    if has("cover-logo"){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(height:1cm)
      block(width:100%,height:1cm,above:0pt,below:0pt,align(center+horizon,s("cover-logo")))
    }else{v(1cm)}
    v(12pt)
    inst()
    v(1fr)
    cl(up(meta.title),sz:16pt,weight:"bold")
    v(1fr)
    if names!=""{cl(names)}
    v(1fr)
    cl(degree)
    v(1fr)
    cl(if g("year")!="" {[Ankara, #g("year")]}else{[Ankara]})
    v(15mm)
    next()
  }
  cl(up(meta.title),sz:size)
  v(1fr)
  if names!=""{cl(names)}
  v(1fr)
  inst()
  v(1fr)
  cl(degree)
  v(1fr)
  cl(if g("year")!="" {[Ankara, #g("year")]}else{[Ankara]})
  v(15mm)
  next()
  set page(numbering:"i",footer:none,header:none)
  counter(page).update(1)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:14pt)
  show heading:set block(above:18pt,below:18pt,sticky:true)
  let front-title(t,listed:true)=align(center,heading(level:1,outlined:listed,numbering:none,t))
  let signature(who)=block(width:100%,{line(length:100%,stroke:.4pt);align(left,text(size:11pt,who))})
  if named {
    {
      set par(leading:4pt,spacing:8pt)
      front-title([KABUL VE ONAY])
      if has("approval"){s("approval")}else{
        [#names tarafından hazırlanan “#meta.title” başlıklı bu çalışma, #g("defense_date") tarihinde yapılan savunma sınavı sonucunda başarılı bulunarak jürimiz tarafından #degree olarak kabul edilmiştir.]
        let members=g("committee").split("\n").filter(x=>x!="")
        for e in ((g("chair"),"Başkan"),(g("advisor"),"Danışman"),..range(3).map(i=>(members.at(i,default:""),"Üye"))){
          v(25pt);align(right,block(width:70%,signature([#e.first() (#e.last())])))
        }
        if g("coadvisor")!=""{[Bu tez çalışmasında Sayın #g("coadvisor") Ortak Danışman olarak görev almıştır.]}
        v(16pt)
        [Yukarıdaki imzaların adı geçen öğretim üyelerine ait olduğunu onaylarım.]
        v(18pt)
        cl(g("director"))
        cl([Enstitü Müdürü])
      }
    }
    next()
    {
      set text(size:10pt)
      set par(leading:3.2pt,spacing:10pt)
      show heading:set text(size:10pt)
      v(43pt)
      front-title([YAYIMLAMA VE FİKRİ MÜLKİYET HAKLARI BEYANI])
      if has("copyright"){s("copyright")}else{
        [Enstitü tarafından onaylanan lisansüstü tezimin tamamını veya herhangi bir kısmını, basılı (kağıt) ve elektronik formatta arşivleme ve aşağıda verilen koşullarla kullanıma açma iznini Hacettepe Üniversitesine verdiğimi bildiririm. Bu izinle Üniversiteye verilen kullanım hakları dışındaki tüm fikri mülkiyet haklarım bende kalacak, tezimin tamamının ya da bir bölümünün gelecekteki çalışmalarda (makale, kitap, lisans ve patent vb.) kullanım hakları bana ait olacaktır.]
        parbreak()
        [Tezin kendi orijinal çalışmam olduğunu, başkalarının haklarını ihlal etmediğimi ve tezimin tek yetkili sahibi olduğumu beyan ve taahhüt ederim. Tezimde yer alan telif hakkı bulunan ve sahiplerinden yazılı izin alınarak kullanılması zorunlu metinleri yazılı izin alınarak kullandığımı ve istenildiğinde suretlerini Üniversiteye teslim etmeyi taahhüt ederim.]
        parbreak()
        [Yükseköğretim Kurulu tarafından yayınlanan “Lisansüstü Tezlerin Elektronik Ortamda Toplanması, Düzenlenmesi ve Erişime Açılmasına İlişkin Yönerge” kapsamında tezim aşağıda belirtilen koşullar haricince YÖK Ulusal Tez Merkezi / H.Ü. Kütüphaneleri Açık Erişim Sisteminde erişime açılır.]
        parbreak()
        let check(key,v)=grid(columns:(14pt,1fr),align:left+top,box(width:9pt,height:9pt,stroke:.4pt,align(center+horizon,if g("embargo")==key{[×]}else{[]})),v)
        check("patent",[Enstitü / Fakülte yönetim kurulu kararı ile tezimin erişime açılması mezuniyet tarihimden itibaren 2 yıl ertelenmiştir. (1)])
        check("reason",[Enstitü / Fakülte yönetim kurulunun gerekçeli kararı ile tezimin erişime açılması mezuniyet tarihimden itibaren #g("embargo_months") ay ertelenmiştir. (2)])
        check("confidential",[Tezimle ilgili gizlilik kararı verilmiştir. (3)])
        align(right,stack(dir:ttb,spacing:6pt,g("declaration_date"),line(length:60pt,stroke:.4pt),names))
        set text(size:8pt)
        [“Lisansüstü Tezlerin Elektronik Ortamda Toplanması, Düzenlenmesi ve Erişime Açılmasına İlişkin Yönerge”]
        [(1) Madde 6. 1. Lisansüstü tezle ilgili patent başvurusu yapılması veya patent alma sürecinin devam etmesi durumunda, tez danışmanının önerisi ve enstitü anabilim dalının uygun görüşü üzerine enstitü veya fakülte yönetim kurulu iki yıl süre ile tezin erişime açılmasının ertelenmesine karar verebilir.]
        [(2) Madde 6. 2. Yeni teknik, materyal ve metotların kullanıldığı, henüz makaleye dönüşmemiş veya patent gibi yöntemlerle korunmamış ve internetten paylaşılması durumunda 3. şahıslara veya kurumlara haksız kazanç imkanı oluşturabilecek bilgi ve bulguları içeren tezler hakkında tez danışmanının önerisi ve enstitü anabilim dalının uygun görüşü üzerine enstitü veya fakülte yönetim kurulunun gerekçeli kararı ile altı ayı aşmamak üzere tezin erişime açılması engellenebilir.]
        [(3) Madde 7. 1. Ulusal çıkarları veya güvenliği ilgilendiren, emniyet, istihbarat, savunma ve güvenlik, sağlık vb. konulara ilişkin lisansüstü tezlerle ilgili gizlilik kararı, tezin yapıldığı kurum tarafından verilir. Kurum ve kuruluşlarla yapılan işbirliği protokolü çerçevesinde hazırlanan lisansüstü tezlere ilişkin gizlilik kararı ise, ilgili kurum ve kuruluşun önerisi ile enstitü veya fakültenin uygun görüşü üzerine üniversite yönetim kurulu tarafından verilir. Gizlilik kararı verilen tezler Yükseköğretim Kuruluna bildirilir. Madde 7.2. Gizlilik kararı verilen tezler gizlilik süresince enstitü veya fakülte tarafından gizlilik kuralları çerçevesinde muhafaza edilir, gizlilik kararının kaldırılması halinde Tez Otomasyon Sistemine yüklenir.]
        [\* Tez danışmanının önerisi ve enstitü anabilim dalının uygun görüşü üzerine enstitü veya fakülte yönetim kurulu tarafından karar verilir.]
      }
    }
    next()
    front-title([ETİK BEYAN])
    if has("declaration"){s("declaration")}else{
      [Bu çalışmadaki bütün bilgi ve belgeleri akademik kurallar çerçevesinde elde ettiğimi, görsel, işitsel ve yazılı tüm bilgi ve sonuçları bilimsel ahlak kurallarına uygun olarak sunduğumu, kullandığım verilerde herhangi bir tahrifat yapmadığımı, yararlandığım kaynaklara bilimsel normlara uygun olarak atıfta bulunduğumu, tezimin kaynak gösterilen durumlar dışında özgün olduğunu, #g("advisor") danışmanlığında tarafımdan üretildiğini ve Hacettepe Üniversitesi Sosyal Bilimler Enstitüsü Tez Yazım Yönergesine göre yazıldığını beyan ederim.]
    }
    v(24pt)
    align(right,stack(dir:ttb,spacing:8pt,line(length:70pt,stroke:.4pt),names))
    next()
  }
  let front-header()=context {
    let start=query(metadata.where(value:"hacettepe-front")).first().location().page()
    align(right,text(size:11pt,numbering("i",here().page() - start + 4)))
  }
  set page(numbering:"i",number-align:top+right,footer:none,header:front-header(),header-ascent:13.35mm)
  counter(page).update(4)
  metadata("hacettepe-front")
  let front(t,k)={front-title(t);s(k);next()}
  if named and has("dedication"){front([ADAMA],"dedication")}
  if named and has("acknowledgements"){front([TEŞEKKÜR],"acknowledgements")}
  let abstract(en:false)={
    front-title(if en{[ABSTRACT]}else{[ÖZET]})
    v(48pt)
    let author=if named{g("author_citation",d:names)}else{""}
    [#author#if author!=""{[. ]}#if en{g("title_en",d:meta.title)}else{meta.title}, #if en{degree-en}else{degree}, Ankara#if g("year")!=""{[, #g("year")]}.]
    parbreak()
    s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{parbreak();block(strong(if en{[Keywords]}else{[Anahtar Sözcükler]}));block(kw.join(", "))}
    next()
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  context if query(heading.where(outlined:true)).len()>0{
    front-title([İÇİNDEKİLER])
    set par(leading:4pt,spacing:5pt)
    show outline.entry.where(level:1):it=>{
      let el=it.element
      let special=el.body in ([GİRİŞ],[Giriş],[SONUÇ],[Sonuç])
      let chapter=el.numbering=="1.1."
      let prefix=if special {[]} else if chapter {[#(counter(heading).at(el.location()).first()). BÖLÜM:]} else {it.prefix()}
      link(el.location(),block(width:100%,[#if prefix!=[]{[#prefix ]}#upc(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
    }
    outline(title:none,depth:4,indent:auto)
    next()
  }
  if has("symbols"){front([SİMGELER VE KISALTMALAR DİZİNİ],"symbols")}
  let lists(t,target)=context if query(target).len()>0{
    front-title(t);set par(leading:3pt,spacing:5pt);outline(title:none,target:target);next()
  }
  lists([TABLOLAR DİZİNİ],figure.where(kind:table,outlined:true))
  lists([ŞEKİLLER DİZİNİ],figure.where(kind:image,outlined:true))
  if has("preface"){front([ÖNSÖZ],"preface")}
  let body-header()=context {
    let start=query(metadata.where(value:"hacettepe-body")).first().location().page()
    align(right,text(size:11pt,str(here().page() - start + 1)))
  }
  set page(numbering:"1",number-align:top+right,footer:none,header:body-header(),header-ascent:13.35mm)
  counter(page).update(1)
  metadata("hacettepe-body")
  counter(heading).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure:set block(above:18pt,below:18pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(clearance:13pt)
  show quote.where(block:true):it=>block(inset:(x:1cm),{
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt)
    it.body
  })
  {
    set heading(numbering:"1.1.")
    show heading:set block(above:24pt,below:18pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      let n=counter(heading).at(h.location()).first()
      let title=if h.body in ([GİRİŞ],[Giriş],[SONUÇ],[Sonuç]) {upc(h.body)} else {[#(n). BÖLÜM\ #upc(h.body)]}
      {set par(leading:20.2pt,spacing:36pt);align(center,text(size:14pt,weight:"bold",title))}
      if h.body in ([GİRİŞ],[Giriş]){counter(heading).update(0)}
    }
    show heading.where(level:2):h=>block(sticky:true,above:24pt,below:18pt,inset:(left:1cm),text(size:size,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #upc(h.body)]))
    show heading.where(level:3):h=>block(sticky:true,above:24pt,below:18pt,inset:(left:1cm),text(size:size,weight:"bold",h))
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size,weight:"bold")
    s("body")
  }
  if has("bibliography"){next();front-title([KAYNAKÇA]);render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:1cm)}
  if has("appendix") or (named and (has("originality-report") or has("ethics-approval"))){
    next()
    counter(heading).update(0)
    set heading(numbering:"EK 1.",supplement:[Ek])
    show heading.where(level:1):h=>{next();h}
    if named and has("originality-report"){heading(level:1)[ORİJİNALLİK RAPORU];s("originality-report")}
    if named and has("ethics-approval"){heading(level:1)[ETİK KURUL/KOMİSYON İZNİ YA DA MUAFİYET FORMU];s("ethics-approval")}
    if has("appendix"){
      let a=s("appendix")
      let ns=if a.has("children"){a.children}else{(a,)}
      if ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){a}else{heading(level:1)[Ek];a}
    }
  }
  if named and has("biography"){next();front-title([ÖZGEÇMİŞ]);s("biography")}
}
