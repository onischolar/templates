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
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let deg=l(if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]},if doctor{[Doctoral Thesis]}else{[Master of Science Thesis]})
  let upperdeg=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=g("date")
  let jury=priv("jury").split(";").map(str.trim).filter(has)
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let row(v)=if has(v){v;parbreak()}
  let foot(style)=context align(center,counter(page).display(style))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show: oni-academic-defaults.with(continued:(none,l("(devam)","(continued)"),l("(devam)","(continued)")),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:20mm,y:30mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let front(t,outlined:true,left:false)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(if left{start}else{center},it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  if g("export_mode",d:"complete")=="complete"{
    set page(margin:(left:47.5mm,right:52.5mm,top:170mm,bottom:87mm))
    align(center,{
      text(size:if meta.title.len()>110{10pt}else{12pt},weight:"bold",up(meta.title))
      v(12pt)
      if has(author){strong(author)}
    })
    next()
  }
  set page(margin:(left:40mm,right:20mm,y:30mm))
  align(center,{
    image("assets/emblem.png",width:40mm,height:40mm,alt:"Bursa Uludağ Üniversitesi")
    v(5mm)
    strong(l([T.C. \ BURSA ULUDAĞ ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ],[T.C. \ BURSA ULUDAĞ UNIVERSITY \ GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES]))
    v(1fr)
    strong(up(meta.title))
    v(1fr)
    row(author)
    if has(priv("orcid")){row(priv("orcid"))}
    v(1fr)
    if has(adv){row(adv);row(l([(Danışman)],[(Supervisor)]))}
    if has(co){row(co);row(l([(İkinci Danışman)],[(Co-supervisor)]))}
    v(1fr)
    strong(l(upperdeg,if doctor{[PhD THESIS]}else{[MSc THESIS]}))
    if has(dep){parbreak();strong(l([#up(dep) ANABİLİM DALI],[DEPARTMENT OF #up(dep)]))}
    v(1fr)
    row(if has(date){[BURSA – #date]}else{[BURSA]})
    l([Her Hakkı Saklıdır.],[All Rights Reserved])
  })
  next()
  if named and (has(author) or has(s("approval"))){
    front(l([TEZ ONAYI],[THESIS APPROVAL]),outlined:false)
    set par(leading:single,spacing:6pt,justify:true)
    l([#author tarafından hazırlanan “#meta.title” adlı tez çalışması aşağıdaki jüri tarafından #if has(priv("decision")){[#priv("decision") ile]} Bursa Uludağ Üniversitesi Fen Bilimleri Enstitüsü #dep Anabilim Dalı’nda #upperdeg olarak kabul edilmiştir.],[This thesis entitled “#meta.title” and prepared by #author has been accepted as a #deg at Bursa Uludağ University Graduate School of Natural and Applied Sciences, Department of #dep by the jury below.])
    if has(s("approval")){parbreak();s("approval")}
    let info(role,details)=if has(details){v(4mm);grid(columns:(33mm,1fr),align:left+top,role,details)}
    info(l([Danışman:],[Supervisor:]),{row(adv);row(priv("advisor_orcid"));row(priv("advisor_affiliation"))})
    if has(co){info(l([İkinci Danışman:],[Co-supervisor:]),{row(co);row(priv("coadvisor_orcid"));row(priv("coadvisor_affiliation"))})}
    let sig(role,entry)=if has(entry){
      let parts=entry.split("|").map(str.trim).filter(has)
      v(5mm)
      grid(columns:(22mm,1fr,30mm),align:left+top,role,{for x in parts{row(x)}},{v(9mm);line(length:30mm)})
    }
    sig(l([Başkan:],[Chair:]),priv("jury_chair"))
    for j in jury{sig(l([Üye:],[Member:]),j)}
    v(8mm)
    align(center,l([Yukarıdaki sonucu onaylarım \ #priv("director") \ Enstitü Müdürü \ #priv("defense_date")],[I approve the above result \ #priv("director") \ Director of the Graduate School \ #priv("defense_date")]))
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    if tr{front([BİLİMSEL ETİK BİLDİRİM SAYFASI],outlined:false)}
    set par(leading:single,spacing:6pt,justify:true)
    if tr{
    [Bursa Uludağ Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına uygun olarak hazırladığım bu tez çalışmasında;]
    list(
      [tez içindeki bütün bilgi ve belgeleri akademik kurallar çerçevesinde elde ettiğimi,],
      [görsel, işitsel ve yazılı tüm bilgi ve sonuçları bilimsel ahlak kurallarına uygun olarak sunduğumu,],
      [başkalarının eserlerinden yararlanılması durumunda ilgili eserlere bilimsel normlara uygun olarak atıfta bulunduğumu,],
      [atıfta bulunduğum eserlerin tümünü kaynak olarak gösterdiğimi,],
      [kullanılan verilerde herhangi bir tahrifat yapmadığımı,],
      [ve bu tezin herhangi bir bölümünü bu üniversite veya başka bir üniversitede başka bir tez çalışması olarak sunmadığımı])
    [beyan ederim.]
    }else{
      [I declare that this thesis has been written in accordance with the following thesis writing rules of the Bursa Uludağ University Graduate School of Natural and Applied Sciences;]
      list([All the information and documents in the thesis are based on academic rules,],[audio, visual and written information and results are in accordance with the scientific code of ethics,],[where the works of others are used, I have provided attribution in accordance with scientific norms,],[I have included all attributed sources as references,],[I have not tampered with the data used,],[and I do not present any part of this thesis as another thesis work at this university or any other university.])
    }
    if has(s("declaration")){parbreak();s("declaration")}
    v(14mm)
    align(right,[#priv("defense_date") \ #l([İmza],[Signature]) \ #author])
    next()
  }
  if named and has(author){
    front([TEZ YAYINLANMA \ FİKRİ MÜLKİYET HAKLARI BEYANI],outlined:false)
    set par(leading:single,spacing:13.8pt,justify:true)
    [Enstitü tarafından onaylanan lisansüstü tezin/raporun tamamını veya herhangi bir kısmını, basılı (kâğıt) ve elektronik formatta arşivleme ve aşağıda verilen koşullarla kullanıma açma izni Bursa Uludağ Üniversitesi’ne aittir. Bu izinle Üniversiteye verilen kullanım hakları dışındaki tüm fikri mülkiyet hakları ile tezin tamamının ya da bir bölümünün gelecekteki çalışmalarda (makale, kitap, lisans ve patent vb.) kullanım hakları tarafımıza ait olacaktır. Tezde yer alan telif hakkı bulunan ve sahiplerinden yazılı izin alınarak kullanılması zorunlu metinlerin yazılı izin alınarak kullanıldığını ve istenildiğinde suretlerini Üniversiteye teslim etmeyi taahhüt ederiz.]
    parbreak()
    [Yükseköğretim Kurulu tarafından yayınlanan “Lisansüstü Tezlerin Elektronik Ortamda Toplanması, Düzenlenmesi ve Erişime Açılmasına İlişkin Yönerge” kapsamında, yönerge tarafından belirtilen kısıtlamalar olmadığı takdirde tezin YÖK Ulusal Tez Merkezi / B.U.Ü. Kütüphanesi Açık Erişim Sistemi ve üye olunan diğer veri tabanlarının (Proquest veri tabanı gibi) erişimine açılması uygundur.]
    v(12mm)
    grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,
      [Danışman Adı-Soyadı \ #adv \ Tarih: #priv("defense_date")], [Öğrencinin Adı-Soyadı \ #author \ Tarih: #priv("defense_date")])
    v(25mm)
    grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,
      [İmza \ Bu bölüme kişinin kendi el yazısı ile okudum anladım yazmalı ve imzalanmalıdır.],
      [İmza \ Bu bölüme kişinin kendi el yazısı ile okudum anladım yazmalı ve imzalanmalıdır.])
    next()
  }
  set page(numbering:"i",footer:foot("i"))

  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      row(if ist{if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}}else if doctor{[PhD Thesis]}else{[MSc Thesis]})
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{upper(ti.replace("i","İ").replace("ı","I"))}else{upper(ti)}))}
      row(author)
      row(if ist{[Bursa Uludağ Üniversitesi \ Fen Bilimleri Enstitüsü]}else{[Bursa Uludağ University \ Graduate School of Natural and Applied Sciences]})
      let dp=if ist==tr{dep}else{g("department_other")}
      if has(dp){row(if ist{[#dp Anabilim Dalı]}else{[Department of #dp]})}
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[İkinci Danışman:]}else{[Co-supervisor:]} #co])}
    })
    v(12pt)
    set par(justify:true,leading:single,spacing:single,first-line-indent:0pt)
    c
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();v(6pt);[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    if has(date) or has(g("page_count")){parbreak();v(6pt);[#if ist==tr{date}else{g("date_other")} #if has(g("page_count")){[, #g("page_count") #if ist{[sayfa]}else{[pages]}]}]}
    next()
  }
  abstract(abs-tr,true)
  abstract(abs-en,false)
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(priv("funding"))){
    front(l([ÖNSÖZ VE/VEYA TEŞEKKÜR],[PREFACE AND/OR ACKNOWLEDGEMENTS]))
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(priv("funding")){parbreak();[#priv("funding") #priv("funding_number")]}
    align(right,[#author \ #priv("defense_date")])
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]),left:false,outlined:false)
    align(right,strong(l([Sayfa],[Page])))
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context{
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==l([Ek],[Appendix]){
        link(loc,it.indented([#l([EK],[APPENDIX]) #numbering("1",counter(heading).at(loc).first()):],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      }else if el.numbering!=none{
        it
      }else{it}
    }
    outline(title:none,depth:3,indent:5mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t,left:false);align(right,strong(l([Sayfa],[Page])));outline(title:none,target:target);next()}
  if has(s("symbols")) or has(s("abbreviations")){front(l([SİMGELER VE KISALTMALAR DİZİNİ],[SYMBOLS AND ABBREVIATIONS]));if has(s("symbols")){strong(l([Simgeler],[Symbols]));parbreak();s("symbols")};if has(s("abbreviations")){parbreak();v(12pt);strong(l([Kısaltmalar],[Abbreviations]));parbreak();s("abbreviations")};next()}
  listing(l([ŞEKİLLER DİZİNİ],[FIGURES]),figure.where(kind:image))
  listing(l([ÇİZELGELER DİZİNİ],[TABLES]),figure.where(kind:table))
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:0pt,leading:lead,spacing:29.4pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:29.4pt,below:29.4pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular")
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:13.8pt)
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures");s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKLAR],[REFERENCES]),left:false)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:single,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    context {
      let hs=query(heading.where(supplement:l([Ek],[Appendix]),level:1))
      if hs.len()>1{
        front(l([EKLER],[APPENDICES]));v(1fr)
        for (i,h) in hs.enumerate(){[#l([EK],[APPENDIX]) #(i+1): #h.body];parbreak()}
        v(1fr);next()
      }
    }
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      context if counter(heading).get().first()>1{next()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([EK],[APPENDIX]) #counter(heading).display("1"): #it.body]
    }
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    show figure.where(kind:table):set figure(supplement:l([Ek Çizelge],[Appendix Table]))
    show figure.where(kind:image):set figure(supplement:l([Ek Şekil],[Appendix Figure]))
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and has(s("ethics-decision")){next();front(l([ETİK KURUL ONAYI],[ETHICS COMMITTEE APPROVAL]));s("ethics-decision")}
  if named and has(s("publications")){next();front(l([TEZDEN ÜRETİLMİŞ ESERLER],[PUBLICATIONS]));s("publications")}
  if named and has(s("vita")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
