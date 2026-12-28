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
  show: oni-academic-defaults.with(continued:(none,l("(devam)","(continued)"),l("(devam)","(continued)")),repeat-caption:true,table-align:left)
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:30mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let front(t,outlined:true,left:false)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(if left{start}else{center},it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  let university=l([DOKUZ EYLÜL ÜNİVERSİTESİ],[DOKUZ EYLÜL UNIVERSITY])
  let institute=l([FEN BİLİMLERİ ENSTİTÜSÜ],[GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES])
  if g("export_mode",d:"complete")=="complete"{
    align(center,{
      text(size:14pt,top-edge:14pt,weight:"bold",[ #university \ #institute])
      v(1fr)
      text(size:18pt,top-edge:18pt,weight:"bold",up(meta.title))
      v(1fr)
      if has(author){text(size:14pt,top-edge:14pt,weight:"bold",author)}
      v(1fr)
      row(date);[İZMİR]
    })
    next()
  }
  align(center,{
    text(size:18pt,top-edge:18pt,weight:"bold",up(meta.title))
    v(1fr)
    set text(weight:"bold")
    if tr{
      [Dokuz Eylül Üniversitesi Fen Bilimleri Enstitüsü]
      parbreak();deg
      if has(dep){parbreak();[#dep Anabilim Dalı]}
      if has(g("program")){parbreak();[#g("program") Programı]}
    }else{
      [A Thesis Submitted to the \ Graduate School of Natural and Applied Sciences of Dokuz Eylül University \ In Partial Fulfillment of the Requirements for #if doctor{[the Degree of Doctor of Philosophy]}else{[Master of Science]}]
      if has(dep){parbreak();[in Department of #dep]}
      if has(g("program")){parbreak();[#g("program") Program]}
      parbreak();[by]
    }
    v(1fr)
    if has(author){text(size:14pt,top-edge:14pt,author)}
    v(1fr)
    row(date);[İZMİR]
  })
  next()
  counter(page).update(2)
  set page(numbering:"i",footer:foot("i"))
  if named and (has(author) or has(s("approval"))){
    let t=l(if doctor{[DOKTORA TEZİ SINAV SONUÇ FORMU]}else{[YÜKSEK LİSANS TEZİ SINAV SONUÇ FORMU]},if doctor{[Ph.D. THESIS EXAMINATION RESULT FORM]}else{[M.Sc. THESIS EXAMINATION RESULT FORM]})
    front(t)
    set par(leading:lead,spacing:lead,justify:true)
    l([#author tarafından #adv yönetiminde hazırlanan “#meta.title” başlıklı tez tarafımızdan okunmuş, kapsamı ve niteliği açısından bir #deg olarak kabul edilmiştir.],[We have read the thesis entitled “#meta.title” completed by #author under supervision of #adv and certify that it is fully adequate in scope and quality as a thesis for the degree of #if doctor{[Doctor of Philosophy]}else{[Master of Science]}.])
    if has(s("approval")){parbreak();s("approval")}
    let sig(name,role)=if has(name){block(width:100%,align(center,{v(10mm);line(length:55mm);parbreak();name;parbreak();role}))}
    sig(adv,l([Danışman],[Supervisor]))
    if has(co){sig(co,l([İkinci Danışman],[Co-supervisor]))}
    let members=jury
    for (i,pair) in members.chunks(2).enumerate(){
      grid(columns:(1fr,1fr),column-gutter:10mm,align:center+top,
        ..pair.enumerate().map(((j,mem))=>sig(mem,l(if doctor and i==0{[Tez İzleme Komitesi Üyesi]}else{[Jüri Üyesi]},if doctor and i==0{[Thesis Committee Member]}else{[Examining Committee Member]}))))
    }
    v(8mm)
    align(center,{line(length:50mm);parbreak();row(priv("director"));l([Müdür \ Fen Bilimleri Enstitüsü],[Director \ Graduate School of Natural and Applied Sciences])})
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(priv("funding"))){
    front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]))
    set par(first-line-indent:(amount:5mm,all:true),leading:lead,spacing:29.4pt,justify:true)
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(priv("funding")){parbreak();[#priv("funding") #priv("funding_number")]}
    if has(co){parbreak();[#l([İkinci Danışman:],[Co-supervisor:]) #co]}
    align(right,author)
    next()
  }
  let words-tr=("BİR","İKİ","ÜÇ","DÖRT","BEŞ","ALTI","YEDİ","SEKİZ","DOKUZ","ON","ON BİR","ON İKİ","ON ÜÇ","ON DÖRT","ON BEŞ","ON ALTI","ON YEDİ","ON SEKİZ","ON DOKUZ","YİRMİ")
  let words-en=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE","THIRTEEN","FOURTEEN","FIFTEEN","SIXTEEN","SEVENTEEN","EIGHTEEN","NINETEEN","TWENTY")
  let chapter(n)=l([BÖLÜM],[CHAPTER])+[ ]+l(words-tr,words-en).at(n - 1,default:str(n))

  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    let ti=if ist==tr{meta.title}else{g("title_other")}
    if has(ti){align(center,strong(if ist{upper(ti.replace("i","İ").replace("ı","I"))}else{upper(ti)}));v(12pt)}
    front(if ist{[ÖZ]}else{[ABSTRACT]})
    v(12pt)
    set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:5mm,all:true))
    c
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();v(6pt);[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    
    next()
  }
  if tr{abstract(abs-tr,true);abstract(abs-en,false)}else{abstract(abs-en,false);abstract(abs-tr,true)}
  
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]),left:true,outlined:false)
    align(right,strong(l([Sayfa],[Page])))
    set par(leading:lead,spacing:lead)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context{
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==l([Ek],[Appendix]){
        link(loc,it.indented([#l([EK],[APPENDIX]) #numbering("1",counter(heading).at(loc).first()):],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      }else if el.numbering!=none{
        link(loc,it.indented([#chapter(counter(heading).at(loc).first()) –],[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))
      }else{it}
    }
    outline(title:none,depth:5,indent:5mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t,left:true);align(right,strong(l([Sayfa],[Page])));outline(title:none,target:target);next()}
  listing(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([TABLOLAR LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("abbreviations")){front(l([KISALTMALAR],[ABBREVIATIONS]),left:true);s("abbreviations");next()}
  if has(s("symbols")){front(l([SEMBOLLER LİSTESİ],[LIST OF SYMBOLS]),left:true);s("symbols");next()}
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:(amount:5mm,all:true),leading:lead,spacing:29.4pt,justify:true)
  set heading(numbering:"1.1",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:29.4pt,below:29.4pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context block(width:100%,align(center,[#chapter(counter(heading).get().first()) \ #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]))
  }
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set block(inset:(left:5mm))
  show heading.where(level:5):it=>text(weight:"regular",style:"italic")[#context counter(heading).display(it.numbering) #it.body. ]
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:20.7pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,{
    let cap=[#it.supplement #it.counter.display(it.numbering) #it.body]
    if it.kind==table{align(left,cap)}else{align(center,grid(columns:(auto,),align:left,{set par(justify:true);cap}))}
  })
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  oni-run-in-headings(s("body"),levels:(5,))
  s("figures");s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKLAR],[REFERENCES]),left:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    front(l([EKLER],[APPENDICES]),left:true)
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
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and has(s("ethics-decision")){next();front(l([ETİK KURUL ONAYI],[ETHICS COMMITTEE APPROVAL]));s("ethics-decision")}
  if named and has(s("publications")){next();front(l([TEZDEN ÜRETİLMİŞ ESERLER],[PUBLICATIONS]));s("publications")}
  if named and has(s("vita")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
