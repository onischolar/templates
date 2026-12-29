#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let pair(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree")=="doctor"
  let dt=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let de=if doctor{[Doctoral Thesis]}else{[Master’s Thesis]}
  let lead=8.7pt
  let single=1.8pt
  let new()=pagebreak(weak:true)
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let turk-title=if tr{meta.title}else{g("title_tr")}
  let en-title=if tr{g("title_en")}else{meta.title}
  let body-present=has(a) or ("body","preface","acknowledgements","originality","ethics","symbols","abbreviations","abstract","abstract-tr","abstract-en","extended-summary","bibliography","bib_manual","appendix").any(k=>has(s(k)))
  let t-ab=if tr{pair(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let e-ab=if tr{s("abstract-en")}else{pair(s("abstract"),s("abstract-en"))}
  let ext=if tr{s("extended-summary")}else{pair(s("extended-summary"),t-ab)}
  let tk=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let ek=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let footer(n)=context align(center,counter(page).display(n))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show:oni-academic-defaults.with(continued:(none,l("(Devamı)","(Continued)"),l("(Devamı)","(Continued)")),repeat-caption:true)
  show:oni-figures
  let app-label=l([Ek],[Appendix])
  show ref:r=>context if r.element!=none and r.element.func()==heading and r.element.level==1 and r.element.supplement==app-label{
    link(r.target,[#l([EK-],[APPENDIX-])#numbering("1",counter(heading).at(r.element.location()).first())])
  }else{r}
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:20.7pt,justify:true)
  let front(t,listed:true)={
    show heading:set text(weight:"bold",size:12pt)
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:listed,t)
  }
  if g("export_mode")=="extended-summary"{front([GENİŞLETİLMİŞ TÜRKÇE ÖZET]);ext;return}
  align(center,{
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    grid(columns:(27mm,1fr,27mm),gutter:3mm,align:center+horizon,
      image("assets/university.png",width:27mm,alt:"Necmettin Erbakan Üniversitesi"),
      strong[T.C. \ NECMETTİN ERBAKAN ÜNİVERSİTESİ \ EĞİTİM BİLİMLERİ ENSTİTÜSÜ],
      image("assets/institute.png",width:27mm,alt:"Eğitim Bilimleri Enstitüsü"))
    v(10mm)
    if has(g("department")){strong(g("department"));parbreak()}
    if has(g("program")){strong(g("program"))}
    v(13mm)
    strong(dt)
    v(1fr)
    strong(if tr{up(meta.title)}else{upper(meta.title)})
    v(1fr)
    if has(a){strong(a);if has(pv("orcid")){parbreak();[ORCID: #pv("orcid")]}}
    if has(pv("advisor")){v(13mm);[Danışman];parbreak();pv("advisor");if has(pv("advisor_orcid")){parbreak();[ORCID: #pv("advisor_orcid")]}}
    if has(pv("coadvisor")){v(10mm);[İkinci Danışman];parbreak();pv("coadvisor");if has(pv("coadvisor_orcid")){parbreak();[ORCID: #pv("coadvisor_orcid")]}}
    v(1fr)
    if has(pv("funding")){pv("funding");v(9mm)}
    [Konya #g("year")]
  })
  if not body-present{return}
  new()
  counter(page).update(2)
  set page(numbering:"i",footer:footer("i"))
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(pv("funding"))){
    front(l([ÖN SÖZ (TEŞEKKÜR)],[PREFACE (ACKNOWLEDGEMENTS)]))
    pair(s("preface"),s("acknowledgements"))
    if has(pv("funding")){parbreak();pv("funding")}
    new()
  }
  front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
  set par(first-line-indent:0pt,leading:single,spacing:3pt)
  show outline.entry.where(level:1):set text(weight:"bold")
  outline(title:none,depth:3,indent:7mm)
  new()
  if named and (has(s("originality")) or has(pv("similarity")) or has(pv("similarity_date")) or has(g("pages"))){
    front([TEZ ÇALIŞMASI ORİJİNALLİK RAPORU])
    if has(pv("similarity")){
      [#meta.title başlıklı tez çalışmamın #if has(g("pages")){[#g("pages") sayfalık kısmına ilişkin,]} #if has(pv("similarity_date")){[#pv("similarity_date") tarihinde]} Turnitin adlı intihal tespit programından alınmış olan orijinallik raporuna göre, tezimin benzerlik oranı %#pv("similarity") olarak belirlenmiştir.]
      parbreak()
      [Uygulanan filtrelemeler:]
      for x in ([Tez çalışması orijinallik raporu sayfası hariç],[Bilimsel etik beyannamesi sayfası hariç],[Önsöz hariç],[İçindekiler hariç],[Simgeler ve kısaltmalar hariç],[Kaynaklar hariç],[Alıntılar dahil],[7 kelimeden daha az örtüşme içeren metin kısımları hariç]){parbreak();x}
      parbreak()
      [Necmettin Erbakan Üniversitesi Tez Çalışması Orijinallik Raporu Uygulama Esaslarını inceledim ve tez çalışmamın, bu uygulama esaslarında belirtilen azami benzerlik oranının (%30) altında olduğunu ve intihal içermediğini; aksinin tespit edileceği muhtemel durumda doğabilecek her türlü hukuki sorumluluğu kabul ettiğimi ve yukarıda vermiş olduğum bilgilerin doğru olduğunu beyan ederim.]
    }else{if has(pv("similarity_date")){pv("similarity_date");parbreak()};if has(g("pages")){[Sayfa Sayısı: #g("pages")]}}
    if has(s("originality")){parbreak();s("originality")}
    new()
  }
  if named and (has(a) or has(s("ethics"))){
    front([BİLİMSEL ETİK BEYANNAMESİ])
    [Bu tezin tamamının kendi çalışmam olduğunu, planlanmasından yazımına kadar tüm aşamalarında bilimsel etiğe ve akademik kurallara özenle riayet edildiğini, tez içindeki bütün bilgilerin etik davranış ve akademik kurallar çerçevesinde elde edilerek sunulduğunu, ayrıca tez hazırlama kurallarına uygun olarak hazırlanan bu çalışmada başkalarının eserlerinden yararlanılması durumunda bilimsel kurallara uygun olarak atıf yapıldığını ve bu kaynakların kaynaklar listesine eklendiğini beyan ederim.]
    if has(s("ethics")){parbreak();s("ethics")}
    new()
  }
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([SİMGELER VE KISALTMALAR],[SYMBOLS AND ABBREVIATIONS]))
    if has(s("symbols")){strong(l([Simgeler],[Symbols]));parbreak();s("symbols")}
    if has(s("abbreviations")){parbreak();strong(l([Kısaltmalar],[Abbreviations]));parbreak();s("abbreviations")}
    new()
  }
  let abstract(c,title,keys,is-tr)={
    front(if is-tr{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if is-tr{"tr"}else{"en"})
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      if is-tr{[Necmettin Erbakan Üniversitesi, Eğitim Bilimleri Enstitüsü]}else{[Necmettin Erbakan University, Graduate School of Educational Sciences]}
      parbreak()
      if has(if is-tr{g("department")}else{g("department_en")}){if is-tr{g("department")}else{g("department_en")};parbreak()}
      if has(if is-tr{g("program")}else{g("program_en")}){if is-tr{g("program")}else{g("program_en")};parbreak()}
      if is-tr{dt}else{de}
      if has(title){v(13.8pt);strong(if is-tr{up(title)}else{upper(title)})}
      if has(a){v(13.8pt);strong(a)}
    })
    v(13.8pt)
    set text(size:10pt)
    set par(leading:1.5pt,spacing:1.5pt,first-line-indent:(amount:12.5mm,all:true))
    c
    if keys.len()>0{parbreak();[#strong(if is-tr{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ").]}
  }
  if tr and (has(t-ab) or tk.len()>0){abstract(t-ab,turk-title,tk,true);new()}
  if has(e-ab) or ek.len()>0{abstract(e-ab,en-title,ek,false);new()}
  counter(page).update(1)
  set page(numbering:"1",footer:footer("1"))
  set text(size:12pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:20.7pt)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single)
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:lead)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic")
  show heading.where(level:1):h=>{
    new()
    if h.numbering!=none{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      align(center,strong(context [#l([BÖLÜM],[CHAPTER]) #counter(heading).display("1")]))
      v(12pt)
      if tr{show regex("[iı]"):x=>up(x.text);show text:upper;h}else{show text:upper;h}
    }else{h}
  }
  show heading.where(level:1):set block(above:0pt,below:12pt)
  set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first()),n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  let last-text(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(last-text).join("")}else if x.has("body"){last-text(x.body)}else{""}
  show figure.caption:c=>context block(width:100%,sticky:true,align(center,[#c.supplement #c.counter.display(c.numbering). #c.body#if not last-text(c.body).ends-with("."){[.]}]))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(1,counter(heading).get().first()),n))],number-align:right)
  show math.equation.where(block:true):set align(left)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(ext) or (not tr and (has(turk-title) or tk.len()>0)){
    new()
    if tr{front([GENİŞLETİLMİŞ TÜRKÇE ÖZET]);[Türkçe tezlerde bu bölüm basılmaz. Metni ayrı dışa aktarmak için genişletilmiş Türkçe özet seçeneğini kullanın.]}
    else{front([GENİŞLETİLMİŞ TÜRKÇE ÖZET]);if has(turk-title){strong(turk-title);parbreak()};ext;if tk.len()>0{parbreak();[#strong[Anahtar Kelimeler:] #tk.join(", ")]}}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    new();front(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:6pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    new();front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      context if counter(heading).get().first()>1{new()}
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,below:12pt,strong([#l([EK-],[APPENDIX-])#context counter(heading).display("1") #h.body]))
    }
    s("appendix")
  }
}
