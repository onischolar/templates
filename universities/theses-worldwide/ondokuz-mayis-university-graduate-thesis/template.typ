#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let author=if has(a) and has(priv("author_surname")) and a.split(" ").len()>1{a.split(" ").slice(0,-1).join(" ")+" "+priv("author_surname")}else{a}
  let degree=g("degree",d:"master")
  let deg=l((master:"Yüksek Lisans Tezi",doctor:"Doktora Tezi",art:"Sanatta Yeterlik").at(degree),(master:"Master’s Thesis",doctor:"Doctoral Thesis",art:"Proficiency in Art").at(degree))
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=(g("month"),g("year")).filter(has).join(" / ")
  let deposit=g("export_mode",d:"complete")=="deposit"
  let font=("Times New Roman",)+latin-serif
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  set text(font:font,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:6pt,justify:false)
  let cover(outer)=align(center,{
    if outer{image("assets/logo-silver.png",height:50mm,alt:"Ondokuz Mayıs University emblem");v(20mm)}
    strong(l([T.C. \ ONDOKUZ MAYIS ÜNİVERSİTESİ \ LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ],[REPUBLIC OF TÜRKİYE \ ONDOKUZ MAYIS UNIVERSITY \ INSTITUTE OF GRADUATE STUDIES]))
    if has(dep){parbreak();strong(up(dep));[ ];l([ANA BİLİM DALI],[DEPARTMENT])}
    if has(g("program")){parbreak();up(g("program"))}
    if not outer{v(4mm);image("assets/institute.jpg",width:77mm,alt:"Institute of Graduate Studies")}
    v(1fr)
    text(size:14pt,top-edge:14pt,weight:"bold",up(meta.title))
    v(1fr)
    deg
    v(1fr)
    if has(author){strong(author)}
    v(1fr)
    if has(adv){l([Danışman],[Supervisor]);parbreak();strong(adv)}
    if has(co){v(6mm);l([II. Danışman],[Co-supervisor]);parbreak();strong(co)}
    v(1fr)
    if not outer and has(priv("funding")){priv("funding");parbreak();v(4pt)}
    [SAMSUN]
    if has(g("year")){parbreak();g("year")}
  })
  if not deposit{
    set page(fill:if degree=="master"{rgb("#172643")}else{rgb("#711d34")})
    set text(fill:rgb("#d7dbe4"))
    cover(true)
    next()
  }
  set page(fill:white)
  if not deposit{v(1pt);pagebreak()}
  cover(false)
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  let front(t)={
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:6pt,below:14pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,t)
  }
  if named and (has(a) or has(s("approval"))){
    front(l([TEZ KABUL VE ONAYI],[THESIS ACCEPTANCE AND APPROVAL]))
    set par(leading:single,spacing:6pt,justify:true)
    l([#author tarafından, #adv danışmanlığında hazırlanan “#strong(meta.title)” başlıklı çalışma, jürimiz tarafından #priv("defense_date") tarihinde #deg olarak kabul edilmiştir.],[The thesis entitled “#strong(meta.title)” prepared by #author under the supervision of #adv was accepted as a #deg on #priv("defense_date").])
    if has(s("approval")){parbreak();s("approval")}
    let members=(adv,co).filter(has)+priv("jury").split(";").map(str.trim).filter(has)
    if members.len()>0{
      table(columns:(20mm,1fr,27mm),align:left+top,stroke:(x:none,y:.5pt),inset:(x:3pt,y:7pt),
        table.header([],strong(l([Unvanı Adı Soyadı],[Name and title])),strong(l([Sonuç],[Decision]))),
        ..members.enumerate().map(((i,j))=>(l(if i==0{[Başkan]}else{[Üye]},if i==0{[Chair]}else{[Member]}),block(width:100%,{j;v(9mm)}),[#sym.square #l([Kabul],[Accept]) \ #sym.square #l([Ret],[Reject])])).flatten())
    }
    l([Bu tez, Enstitü Yönetim Kurulunca belirlenen ve yukarıda adları yazılı jüri üyeleri tarafından uygun görülmüştür.],[This thesis has been approved by the jury appointed by the Institute’s Administrative Board.])
    if has(priv("director")){v(10mm);align(right,[#priv("director") \ #l([Enstitü Müdürü],[Director])])}
    next()
  }
  if named and (has(a) or has(s("declaration"))){
    front(l([BİLİMSEL ETİĞE UYGUNLUK BEYANI],[DECLARATION OF SCIENTIFIC ETHICS]))
    set par(leading:lead,spacing:14.7pt,justify:true,first-line-indent:(amount:10mm,all:true))
    if has(s("declaration")){s("declaration")}else{l([Hazırladığım tezimin bütün aşamalarında bilimsel etiğe ve akademik kurallara riayet ettiğimi, çalışmamda kullandığım alıntılara kaynak gösterdiğimi ve yararlandığım eserlerin Kaynaklar’da gösterilenlerden oluştuğunu beyan ederim.],[I declare that I have complied with scientific ethics and academic rules throughout my thesis and have acknowledged every source used.])}
    let er=g("ethics_required",d:"unset")
    l([Etik Kurul Gerekli mi?],[Ethics committee approval required?])
    parbreak()
    [#if er=="yes"{[☒]}else{sym.square} #l([Evet],[Yes]) #h(20mm) #if er=="no"{[☒]}else{sym.square} #l([Hayır],[No])]
    v(10mm)
    align(right,[#priv("defense_date") \ #author])
    v(12mm)
    align(center,strong(l([TEZ ÇALIŞMASI ÖZGÜNLÜK RAPORU BEYANI],[DECLARATION OF THESIS ORIGINALITY REPORT])))
    parbreak()
    [#l([Tez Başlığı:],[Title:]) #meta.title]
    parbreak()
    if has(priv("similarity")){[#l([Benzerlik oranı:],[Similarity rate:]) #priv("similarity") %];parbreak()}
    if has(priv("single_source")){[#l([Tek kaynak oranı:],[Single-source rate:]) #priv("single_source") %];parbreak()}
    v(8mm)
    align(right,[#priv("defense_date") \ #adv])
    next()
  }
  counter(page).update(3)
  set page(numbering:"i",number-align:bottom+center,footer:context align(center,counter(page).display("i")))
  let explicit=s(if tr{"abstract-tr"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  let abs(c,local)=if has(c){
    let ist=if local{tr}else{not tr}
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if ist{"tr"}else{"en"})
    let title=if local{meta.title}else{g("title_other")}
    let d=if local or not has(g("department_other")){dep}else{g("department_other")}
    let ad=if local or not has(priv("advisor_other")){adv}else{priv("advisor_other")}
    align(center,{
      if has(title){strong(if ist{upper(title.replace("i","İ").replace("ı","I"))}else{upper(title)});parbreak()}
      if has(author){author;parbreak()}
      if ist{[Ondokuz Mayıs Üniversitesi \ Lisansüstü Eğitim Enstitüsü]}else{[Ondokuz Mayıs University \ Institute of Graduate Studies]}
      if has(d){parbreak();d}
      if has(g("program")){parbreak();g("program")}
      parbreak()
      if ist{(master:"Yüksek Lisans",doctor:"Doktora",art:"Sanatta Yeterlik").at(degree)}else{(master:"M.A./M.Sc.",doctor:"Ph.D.",art:"Proficiency in Art").at(degree)}
      if has(date){[, #date]}
      if has(ad){parbreak();[#if ist{[Danışman:]}else{[Supervisor:]} #ad]}
    })
    v(10pt)
    set par(first-line-indent:0pt,leading:single,spacing:7.8pt,justify:true)
    c
    let k=if local{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Sözcükler:]}else{[Keywords:]}) #k]}
    next()
  }
  if tr{abs(main,true);abs(other,false)}else{abs(other,false);abs(main,true)}
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(priv("funding"))){
    front(l([ÖN SÖZ VE TEŞEKKÜR],[PREFACE AND ACKNOWLEDGEMENTS]))
    set par(leading:lead,spacing:14.7pt,justify:true)
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    if has(priv("funding")){parbreak();priv("funding")}
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    set text(size:11pt,top-edge:11pt)
    set par(leading:1.65pt,spacing:1.65pt)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:4,indent:10mm)
    next()
  }
  if has(s("abbreviations")){front(l([SİMGELER VE KISALTMALAR],[SYMBOLS AND ABBREVIATIONS]));s("abbreviations");next()}
  let listing(t,target)=context if query(target).len()>0{front(t);outline(title:none,target:target);next()}
  listing(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([TABLOLAR DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  counter(page).update(1)
  set page(numbering:"1",footer:context {
    let p=here().page()
    let hide=query(heading.where(level:1)).any(h=>h.location().page()==p)
    if not hide{align(center,counter(page).display("1"))}
  })
  set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:14.7pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(weight:"bold",size:12pt,top-edge:12pt)
  show heading:set block(width:100%,sticky:true,above:14.7pt,below:14.7pt)
  show heading:set par(first-line-indent:10mm,leading:lead,spacing:6pt,justify:true)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    let t=context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
    if g("heading_style")=="center"{align(center,t)}else{t}
  }
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  show quote.where(block:true):it=>block(above:12pt,below:12pt,inset:(left:20mm,right:10mm),{
    set text(size:10pt,top-edge:10pt)
    set par(leading:1.5pt,spacing:7.5pt,first-line-indent:5mm,justify:true)
    it.body
    if it.attribution!=none{it.attribution}
  })
  if has(s("introduction")){heading(level:1,l([GİRİŞ],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,l([SONUÇ],[CONCLUSION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:7.65pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next();front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"1.1.",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      context [#l([Ek],[Appendix]) #counter(heading).display("1"): #it.body]
    }
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if has(s("ethics-decision")){next();front(l([ETİK KURULU KARARI],[ETHICS COMMITTEE DECISION]));s("ethics-decision")}
  if named and (has(s("vita")) or has(s("publications")) or has(s("awards")) or has(priv("orcid"))){
    next();front(l([ÖZ GEÇMİŞ],[CURRICULUM VITAE]))
    set par(leading:single,spacing:7.8pt,first-line-indent:10mm)
    s("vita")
    if has(priv("orcid")){parbreak();strong[ORCID NO: ];priv("orcid")}
    if has(s("publications")){parbreak();strong(l([Yayımlanmış Çalışmalar:],[Publications:]));parbreak();s("publications")}
    if has(s("awards")){parbreak();strong(l([Kazanılan Ödüller, Teşvikler ve Burslar:],[Awards and scholarships:]));parbreak();s("awards")}
  }
  if not deposit{next();set page(numbering:none,footer:none);v(1pt)}
}
