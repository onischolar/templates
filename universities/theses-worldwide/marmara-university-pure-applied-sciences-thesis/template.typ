#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang_code=="tr"
  let l(a,b)=if tr{a}else{b}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let author=if named and has(pv("cover_author")){pv("cover_author")}else if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree",d:"master")=="doctor"
  let deg=if doctor{l([DOKTORA TEZİ],[Ph.D. THESIS])}else{l([YÜKSEK LİSANS TEZİ],[MASTER THESIS])}
  let dep=g("department")
  let adv=pv("advisor")
  let co=pv("coadvisor")
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let recto()=pagebreak(to:"odd",weak:true)
  let single=1.8pt
  let lead=8.7pt
  let foot(n)=context align(center,counter(page).display(n))
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,l([(devam)],[(continued)]),l([(devam)],[(continued)])),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outline:true)={
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(left,it.body)
    heading(numbering:none,outlined:outline,t)
    v(12pt)
  }
  let blue=rgb("#2874a8")
  let double-line()={line(length:100%,stroke:(paint:blue,thickness:.5pt));v(1.5pt);line(length:100%,stroke:(paint:blue,thickness:.5pt))}
  let cover(inner:false)={
    grid(columns:(19.5mm,1fr,19.5mm),align:center+horizon,
      image("assets/university-emblem.jpeg",width:19.5mm,alt:"Marmara University emblem"),
      align(center,{
        set text(weight:"bold",size:17.5pt,top-edge:17.5pt)
        row(l([MARMARA ÜNİVERSİTESİ],[MARMARA UNIVERSITY]))
        text(size:16pt,top-edge:16pt,l([FEN BİLİMLERİ ENSTİTÜSÜ],[INSTITUTE FOR GRADUATE STUDIES \ IN PURE AND APPLIED SCIENCES]))
      }),
      image("assets/institute-emblem.jpeg",width:19.5mm,alt:"Institute of Pure and Applied Sciences emblem"))
    v(35mm)
    align(right,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      text(size:19.5pt,top-edge:19.5pt,weight:"bold",hyphenate:false,up(meta.title))
      parbreak()
      double-line()
      v(3pt)
      row(text(size:13.5pt,author))
      if inner and has(pv("student_id")){row([(#pv("student_id"))])}
    })
    v(1fr)
    align(right,{
      row(text(size:14.5pt,weight:"bold",deg))
      if has(dep){row(text(size:15pt,if tr{[#dep Anabilim Dalı]}else{[Department of #dep]}))}
      if has(g("program")){row(text(size:15pt,if tr{[#g("program") Programı]}else{[#g("program") Program]}))}
      v(12mm)
      if has(adv){row(text(size:14.5pt,weight:"bold",l([DANIŞMAN],[Thesis Supervisor])));row(text(size:13.5pt,adv))}
      if has(co){v(5mm);row(text(size:14.5pt,weight:"bold",l([EŞ-DANIŞMAN],[Thesis CO-Supervisor])));row(text(size:13.5pt,co))}
      v(8mm)
      row(text(size:15pt,[#l([İSTANBUL],[ISTANBUL])#if has(g("year")){[, #g("year")]}]))
      align(right,block(width:40mm,double-line()))
    })
  }
  if g("export_mode",d:"complete")=="complete"{cover();next()}
  cover(inner:true);next()
  if named and (has(author) or has(s("approval")) or has(adv)){
    align(center,strong(l([MARMARA ÜNİVERSİTESİ FEN BİLİMLERİ ENSTİTÜSÜ],[MARMARA UNIVERSITY INSTITUTE FOR GRADUATE STUDIES IN PURE AND APPLIED SCIENCES])))
    v(13.8pt)
    set par(first-line-indent:0pt,leading:single,spacing:8pt,justify:true)
    if tr{[Marmara Üniversitesi Fen Bilimleri Enstitüsü #if doctor{[Doktora]}else{[Yüksek Lisans]} öğrencisi #author tarafından hazırlanan “#meta.title” başlıklı tez çalışması #if has(pv("defense_date")){[#pv("defense_date") tarihinde]} savunulmuş ve jüri üyeleri tarafından başarılı bulunmuştur.]}
    else{[#author, a #if doctor{[Doctor of Philosophy]}else{[Master of Science]} student of Marmara University Institute for Graduate Studies in Pure and Applied Sciences, defended the thesis entitled “#meta.title” #if has(pv("defense_date")){[on #pv("defense_date")]} and has been found satisfactory by the jury members.]}
    if has(s("approval")){parbreak();s("approval")}
    parbreak();strong(l([Jüri Üyeleri],[Jury Members]))
    let sig(role,name,org:"")=if has(name){
      v(6mm)
      grid(columns:(1fr,35mm),column-gutter:6mm,align:left+bottom,[#name (#role) #if has(org){linebreak();org}],line(length:35mm,stroke:.5pt))
    }
    sig(l([Danışman],[Advisor]),adv,org:pv("advisor_affiliation"))
    for j in jury{
      let p=j.split("|").map(str.trim)
      sig(l([Üye],[Jury Member]),p.first(),org:p.slice(1).join(", "))
    }
    v(7mm)
    align(center,strong(l([ONAY],[APPROVAL])))
    if tr{[Marmara Üniversitesi Fen Bilimleri Enstitüsü Yönetim Kurulu’nun #if has(pv("committee_date")){[#pv("committee_date") tarihli]} #if has(pv("committee_no")){[#pv("committee_no") sayılı]} kararı ile #author adlı öğrencinin #if has(dep){[#dep Anabilim Dalı]} #if has(g("program")){[#g("program") Programında]} #if doctor{[Doktora]}else{[Yüksek Lisans]} derecesi alması onanmıştır.]}
    else{[Marmara University Institute for Graduate Studies in Pure and Applied Sciences Executive Committee approves that #author be granted the degree of #if doctor{[Doctor of Philosophy]}else{[Master of Science]} #if has(dep){[in Department of #dep]} #if has(g("program")){[, #g("program") Program]} #if has(pv("committee_date")){[on #pv("committee_date")]} #if has(pv("committee_no")){[(Resolution no: #pv("committee_no"))]}.]}
    if has(pv("director")){v(9mm);align(right,[#l([Fen Bilimleri Enstitüsü Müdürü],[Director of the Institute]) \ #pv("director")])}
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:foot("i"))
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(s("declaration"))){
    front(if has(s("preface")){l([ÖNSÖZ],[PREFACE])}else{l([TEŞEKKÜR],[ACKNOWLEDGMENT])})
    set par(first-line-indent:0pt,leading:lead,spacing:14.7pt,justify:true)
    s("preface");if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(s("declaration")){parbreak();strong(l([Beyan],[Declaration]));parbreak();s("declaration")}
    parbreak()
    grid(columns:(1fr,1fr),align:(left,right),strong(g("date")),strong(author))
    recto()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]),outline:false)
    set par(leading:single,spacing:single)
    align(right,strong(l([SAYFA],[PAGE])))
    outline(title:none,depth:3,indent:5mm)
    recto()
  }
  let at=if tr{combine(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let ae=if tr{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let abs(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    let t=if ist==tr{meta.title}else{g("title_other")}
    if has(t){block(width:100%,below:12pt,strong(if ist{upper(t.replace("i","İ").replace("ı","I"))}else{upper(t)}))}
    set par(first-line-indent:0pt,leading:lead,spacing:14.7pt,justify:true)
    c
    let kw=if ist==tr{meta.keywords_list.join(", ")}else{g("keywords_other")}
    if has(kw){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #kw]}
    recto()
  }
  abs(at,true);abs(ae,false)
  if has(s("claim-originality")){
    if doctor{front(l([YENİLİK BEYANI],[CLAIM FOR ORIGINALITY]));s("claim-originality");recto()}
    else{block(width:100%,emph(l([Yenilik beyanı yalnızca doktora tezinde yer alır. Bu bölüm doktora seçeneğinde gösterilir.],[The claim for originality belongs to the doctoral thesis only. Select the doctoral degree to preview this section.])));recto()}
  }
  if has(s("symbols")){front(l([SEMBOLLER],[SYMBOLS]));s("symbols");recto()}
  if has(s("abbreviations")){front(l([KISALTMALAR],[ABBREVIATIONS]));s("abbreviations");recto()}
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:single,spacing:single);outline(title:none,target:target);recto()}
  listing(l([ŞEKİL LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([TABLO LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:0pt,leading:lead,spacing:20.7pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:20.7pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):it=>{
    recto()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#strong([#it.supplement #it.counter.display(it.numbering)]) #it.body]))
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show math.equation:set block(above:12pt,below:12pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  s("body");s("figures");s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    recto();front(l([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:6pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    recto()
    align(center+horizon,front(l([EKLER],[APPENDICES])))
    recto()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      recto()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([EK],[APPENDIX]) #counter(heading).display("1"): #it.body]
    }
    show figure.where(kind:table):set figure(supplement:l([EK],[APPENDIX]),numbering:n=>[#calc.max(counter(heading).get().first(),1)-#l([Tablo],[Table]) #n])
    show figure.where(kind:image):set figure(supplement:l([EK],[APPENDIX]),numbering:n=>[#calc.max(counter(heading).get().first(),1)-#l([Şekil],[Figure]) #n])
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and (has(s("vita")) or has(s("publications"))){
    recto();set page(numbering:none,footer:none);front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]))
    s("vita");if has(s("publications")){parbreak();strong(l([Yayınlar],[Publications]));parbreak();s("publications")}
  }
}
