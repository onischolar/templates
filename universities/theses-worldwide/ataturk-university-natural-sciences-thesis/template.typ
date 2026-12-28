#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={

  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let author=if named and has(priv("cover_author")){priv("cover_author")}else{a}
  let doctor=g("degree",d:"master")=="doctor"
  let deg=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let upperdeg=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=g("date")
  let jury=priv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let tr=meta.lang_code=="tr"
  let foot(style)=context align(center,counter(page).display(style))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show: oni-academic-defaults.with(continued:(none,"(Devam)","(Devam)"),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:30mm,right:20mm,y:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outlined:true,left:false)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(if left{start}else{center},it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  if g("export_mode",d:"complete")=="complete"{
    set page(margin:(top:190mm,bottom:40mm,left:55mm,right:55mm))
    align(center,{
      strong(up(meta.title));v(6pt)
      row(if has(author){strong(author)}else{none})
      if has(adv){row([Danışman: #adv])}
      v(6pt)
      row(strong(deg))
      if has(dep){row(strong([#dep Ana Bilim Dalı]))}
      row(strong(g("year")))
      [(Her hakkı saklıdır.)]
    })
    next()
  }
  set page(margin:(left:30mm,right:20mm,y:20mm))
  align(center,{
    [T.C. \ ATATÜRK ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
    if has(dep){parbreak();[#up(dep) ANA BİLİM DALI]}
    if has(g("branch")){parbreak();[#up(g("branch")) BİLİM DALI]}
    v(1fr)
    row(strong(up(meta.title)))
    if has(g("title_other")){row([(#g("title_other"))])}
    v(1fr)
    row(upperdeg)
    v(1fr)
    row(author)
    v(1fr)
    if has(adv){row([Danışman: #adv])}
    if has(co){row([İkinci Tez Danışmanı: #co])}
    v(1fr)
    row([Erzurum])
    row(date)
  })
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  if named and (has(author) or has(s("approval"))){
    front([KABUL VE ONAY TUTANAĞI],outlined:false)
    strong(meta.title)
    parbreak()
    set par(justify:true,leading:lead,spacing:lead)
    [#adv danışmanlığında, #author tarafından hazırlanan bu çalışma, #priv("defense_date") tarihinde aşağıdaki jüri tarafından #dep Anabilim Dalı #if has(g("branch")){[#g("branch") Bilim Dalı’nda]} #deg olarak #if has(priv("decision")){[#priv("decision") ile]} kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    let signature(role,name,aff:"")=if has(name){
      v(6mm)
      grid(columns:(27mm,1fr,32mm),align:left+bottom,role,[#name #if has(aff){linebreak();aff}],line(length:32mm))
    }
    signature([Jüri Başkanı:],priv("jury_chair"))
    signature([Danışman:],adv,aff:priv("advisor_affiliation"))
    for j in jury{signature([Jüri Üyesi:],j)}
    if has(co){signature([İkinci Tez Danışmanı:],co)}
    v(5mm)
    [Bu tezin Atatürk Üniversitesi Lisansüstü Eğitim ve Öğretim Yönetmeliği’nin ilgili maddelerinde belirtilen şartları yerine getirdiğini onaylarım.]
    v(8mm)
    align(right,[#priv("director") \ Enstitü Müdürü])
    if has(priv("funding")){parbreak();[Bu çalışma #priv("funding") projeleri kapsamında desteklenmiştir.];parbreak();if has(priv("funding_number")){[Proje No: #priv("funding_number")]}}
    next()
  }
  set page(footer:foot("i"))
  if named and (has(author) or has(s("declaration"))){
    align(center,[T.C. \ ATATÜRK ÜNİVERSİTESİ REKTÖRLÜĞÜ \ FEN BİLİMLERİ ENSTİTÜSÜ MÜDÜRLÜĞÜ])
    v(10pt)
    front([ETİK BİLDİRİM VE İNTİHAL BEYAN FORMU],outlined:false)
    set par(leading:single,spacing:6pt,justify:true)
    [#deg olarak #adv danışmanlığında sunulan “#meta.title” başlıklı çalışmanın tarafımızdan bilimsel etik ilkelere uyularak yazıldığını, yararlanılan eserlerin kaynakçada gösterildiğini, Fen Bilimleri Enstitüsü tarafından belirlenmiş olan Turnitin Programı benzerlik oranlarının aşılmadığını ve aşağıdaki oranlarda olduğunu beyan ederiz.]
    let ratios=priv("similarities").split(";").map(str.trim)
    table(columns:(1fr,42mm,32mm),inset:4pt,align:left+top,stroke:0.5pt,
      [Tez Bölümleri],[Tezin Benzerlik Oranı (%)],[Maksimum Oran (%)],
      ..(("Giriş","30"),("Kuramsal Temeller","30"),("Materyal ve Metot","35"),("Araştırma Bulguları ve Tartışma","20"),("Sonuçlar ve Öneriler","20"),("Tezin Geneli","25")).enumerate().map(((i,(t,n)))=>(t,ratios.at(i,default:""),n)).flatten())
    [Not: Yedi kelimeye kadar benzerlikler ile Başlık, Kaynakça, İçindekiler, Teşekkür, Dizin ve Ekler kısımları tarama dışı bırakılabilir. Yukarıdaki azami benzerlik oranları yanında tek bir kaynaktan olan benzerlik oranlarının %5’den büyük olmaması gerekir.]
    [Sunulan bilgilerin doğru olduğunu, aksi halde doğacak hukuki sorumlulukları kabul ettiğimizi beyan ederiz.]
    if has(s("declaration")){parbreak();s("declaration")}
    v(8mm)
    grid(columns:(1fr,1fr),align:left+top,
      [Tez Yazarı (Öğrenci) \ #author \ #v(8mm) İmza:], [Tez Danışmanı \ #adv \ #v(8mm) İmza:])
    if has(priv("embargo")){v(8mm);[YÖKTEZ erişim kararı: #priv("embargo")]}
    next()
  }
  if named and (has(s("acknowledgements")) or has(s("preface")) or has(priv("funding"))){
    front([TEŞEKKÜR])
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(priv("funding")){parbreak();[#priv("funding") #priv("funding_number")];}
    next()
  }

  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      row(strong(if ist{upperdeg}else if doctor{[DOCTORAL DISSERTATION]}else{[MASTER'S THESIS]}))
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{up(ti)}else{upper(ti)}))}
      row(if has(author){strong(author)}else{none})
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[İkinci Tez Danışmanı:]}else{[Co-supervisor:]} #co])}
    })
    v(12pt)
    set par(justify:true,leading:single,spacing:7.8pt,first-line-indent:0pt)
    c
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    let completed=if ist==tr{date}else{g("date_other")}
    let pages=g("page_count")
    if has(completed) or has(pages){
      parbreak()
      align(center,strong([#completed#if has(pages){if has(completed){[, ]};[#pages #if ist{[sayfa]}else{[pages]}]}]))
    }
    next()
  }
  abstract(abs-tr,true)
  abstract(abs-en,false)
  if has(s("body")){
    front([İÇİNDEKİLER])
    
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context {
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==[Ek]{
        link(loc,it.indented([EK #numbering("A",counter(heading).at(loc).first()):],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      }else{link(loc,it.indented(it.prefix(),[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))}
    }
    outline(title:none,depth:3,indent:8mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:single,spacing:single);outline(title:none,target:target);next()}
  listing([TABLOLAR DİZİNİ],figure.where(kind:table))
  listing([ŞEKİLLER DİZİNİ],figure.where(kind:image))
  if has(s("symbols")) or has(s("abbreviations")){
    front([KISALTMALAR VE SİMGELER DİZİNİ])
    s("symbols")
    if has(s("abbreviations")){parbreak();s("abbreviations")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:14.7pt,justify:true)
  set heading(numbering:none,supplement:[Bölüm])
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:26.7pt,below:20.7pt)
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
  show heading.where(level:1):it=>{
    next()
    
    v(48pt)
    block(width:100%,above:0pt,below:24pt,align(center,if it.body.func()==text{up(it.body.text)}else{upper(it.body)}))
  }
  show heading.where(level:3):set block(inset:(left:12.5mm))
  show heading.where(level:4):set block(inset:(left:12.5mm))
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#strong([#it.supplement #it.counter.display(it.numbering).]) #if it.kind==image{strong(it.body)}else{it.body}]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,[GİRİŞ]);s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,[SONUÇ VE ÖNERİLER]);s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front([KAYNAKLAR],left:false)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:single,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    front([EKLER],left:false)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Ek])
    show heading.where(level:1):it=>{
      
      context [EK #counter(heading).display("A"): #it.body]
    }
    
    s("appendix")
  }
  if named and has(s("ethics-decision")){next();front([ETİK KURUL ONAYI]);s("ethics-decision")}
  if named and has(s("publications")){next();front([TEZDEN ÜRETİLMİŞ ESERLER]);s("publications")}
  if named and has(s("vita")){next();front([ÖZGEÇMİŞ]);s("vita")}
}
