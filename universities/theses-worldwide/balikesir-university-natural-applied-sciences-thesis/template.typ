#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={

  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=g("degree",d:"master")
  let doctor=degree=="doctor"
  let deg=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=g("date")
  let jury=priv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,"(devamı)","(devamı)"),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:30mm,right:25mm,y:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outlined:true)={
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  if g("export_mode",d:"complete")=="complete"{
    let pale=if doctor{rgb("#E5D0B9")}else{rgb("#7BBBDF")}
    let mid=if doctor{rgb("#D9BB9B")}else{rgb("#4FA5D5")}
    let deep=if doctor{rgb("#BF8C56")}else{rgb("#2675A0")}
    set page(margin:0pt)
    block(width:210mm,height:297mm,{
      place(top+left,dx:0mm,dy:0mm,rect(width:210mm,height:18mm,fill:pale,stroke:none))
      place(top+left,dx:0mm,dy:18mm,rect(width:98mm,height:175mm,fill:pale,stroke:none))
      place(top+left,dx:0mm,dy:18mm,rect(width:42mm,height:75mm,fill:mid,stroke:none))
      place(top+right,dx:-3mm,dy:4mm,rect(width:151mm,height:62mm,fill:deep,stroke:none))
      place(top+left,dx:5mm,dy:5mm,image("assets/emblem.png",width:40mm,alt:"Balıkesir Üniversitesi"))
      place(top+right,dx:-8mm,dy:12mm,block(width:139mm,align(center,text(size:16pt,top-edge:16pt,weight:"bold",fill:white,{
        [T.C. \ BALIKESİR ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
        if has(dep){parbreak();[#dep Anabilim Dalı]}
      }))))
      place(top+left,dx:18mm,dy:78mm,rotate(-90deg,reflow:true,text(size:24pt,top-edge:24pt,weight:"bold",fill:if doctor{rgb("#986B3A")}else{white},if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]})))
      place(top+right,dx:-8mm,dy:112mm,block(width:153mm,align(center,text(size:24pt,top-edge:24pt,weight:"bold",up(meta.title)))))
      if has(author){place(top+right,dx:-8mm,dy:198mm,block(width:166mm,align(center,text(size:24pt,top-edge:24pt,weight:"bold",up(author)))))}
      if has(g("science_codes")){place(bottom+right,dx:-10mm,dy:-25mm,block(width:75mm,text(size:16pt,top-edge:16pt,fill:rgb("#002060"),[Bilim Kod / Kodları: #g("science_codes")])))}
      place(bottom+left,dx:0mm,dy:0mm,rect(width:210mm,height:18mm,fill:pale,stroke:none))
      place(bottom+center,dy:-5mm,text(size:16pt,top-edge:16pt,weight:"bold",fill:if doctor{rgb("#986B3A")}else{white},if has(date){[BALIKESİR, #date]}else{[BALIKESİR]}))
    })
    next()
  }
  set page(margin:(left:30mm,right:25mm,y:25mm))
  align(center,{
    strong[T.C. \ BALIKESİR ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
    v(7mm)
    image("assets/emblem.png",width:35.7mm,alt:"Balıkesir Üniversitesi")
    v(8mm)
    text(size:14pt,weight:"bold",up(meta.title))
    v(1fr)
    row(if has(author){strong(up(author))}else{none})
    strong(if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]})
    v(8mm)
  })
  if named and (has(adv) or has(co) or jury.len()>0){
    grid(columns:(28mm,1fr),align:left+top,column-gutter:3mm,row-gutter:5pt,
      [Jüri Üyeleri:],{if has(adv){[#adv (Tez Danışmanı)];parbreak()};if has(co){[#co (Eş Danışman)];parbreak()};for j in jury{j;parbreak()}})
  }
  v(1fr)
  align(center,if has(date){[BALIKESİR, #date]}else{[BALIKESİR]})
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  if named and (has(s("approval")) or has(author)){
    front([KABUL VE ONAY],outlined:false)
    set par(justify:true,leading:single,spacing:7pt)
    [#author tarafından hazırlanan “#meta.title” adlı tez çalışmasının savunma sınavı #priv("defense_date") tarihinde yapılmış olup aşağıda verilen jüri tarafından Balıkesir Üniversitesi Fen Bilimleri Enstitüsü #dep Anabilim Dalında #if has(g("branch")){[#g("branch") Bilim Dalında]} #deg olarak #if has(priv("decision")){[#priv("decision") ile]} kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    grid(columns:(1fr,42mm),align:left+top,[*Jüri Üyeleri*],[*İmza*])
    if has(adv){v(6mm);grid(columns:(1fr,42mm),align:left+bottom,[Danışman: #adv #if has(priv("advisor_affiliation")){linebreak();priv("advisor_affiliation")}],line(length:42mm))}
    if has(co){v(6mm);grid(columns:(1fr,42mm),align:left+bottom,[Eş Danışman: #co #if has(priv("coadvisor_affiliation")){linebreak();priv("coadvisor_affiliation")}],line(length:42mm))}
    for j in jury{
      v(6mm)
      grid(columns:(1fr,42mm),align:left+bottom,[Üye: #j],line(length:42mm))
    }
    v(9mm)
    [Jüri üyeleri tarafından kabul edilmiş olan bu tez Balıkesir Üniversitesi Fen Bilimleri Enstitüsü Yönetim Kurulunca onanmıştır.]
    if has(priv("director")){v(12mm);align(right,[#priv("director") \ Enstitü Müdürü])}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front([ETİK BEYAN],outlined:false)
    {
      [Balıkesir Üniversitesi Fen Bilimleri Enstitüsü Tez Yazım Kurallarına uygun olarak tarafımca hazırlanan “#meta.title” başlıklı tezde;]
      list([Tüm bilgi ve belgeleri akademik kurallar çerçevesinde elde ettiğimi,])
      list([Kullanılan veriler ve sonuçlarda herhangi bir değişiklik yapmadığımı,])
      list([Tüm bilgi ve sonuçları bilimsel araştırma ve etik ilkelere uygun şekilde sunduğumu,])
      list([Yararlandığım eserlere atıfta bulunarak kaynak gösterdiğimi,])
      [beyan eder, aksinin ortaya çıkması durumunda her türlü yasal sonucu kabul ederim.]
      if has(s("declaration")){parbreak();s("declaration")}
    }
    v(16mm)
    align(right,[#author \ (imza)])
    next()
  }
  if named and has(priv("funding")){
    align(horizon+center,[Bu tez çalışması #priv("funding") tarafından #if has(priv("funding_number")){[(#priv("funding_number")) nolu proje ile]} desteklenmiştir.])
    next()
  }

  let tr=meta.lang_code=="tr"
  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{up(ti)}else{upper(ti)}))}
      row(if ist{deg}else if doctor{[PhD Thesis]}else{[MSc Thesis]})
      row(author)
      row(if ist{[BALIKESİR ÜNİVERSİTESİ FEN BİLİMLERİ ENSTİTÜSÜ]}else{[BALIKESİR UNIVERSITY INSTITUTE OF SCIENCE]})
      let d=if ist==tr{dep}else{g("department_other")}
      if has(d){row(if ist{[#d Anabilim Dalı]}else{[Department of #d]})}
      let branch=if ist==tr{g("branch")}else{g("branch_other")}
      if has(branch){row(branch)}
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[Eş Danışman:]}else{[Co-Supervisor:]} #co])}
      let at=if ist==tr{date}else{g("date_other")}
      if has(at){row([Balıkesir, #at])}
    })
    v(12pt)
    set par(justify:true,leading:single,spacing:single,first-line-indent:0pt)
    {set par(spacing:13.8pt);c}
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[ANAHTAR KELİMELER:]}else{[KEYWORDS:]}) #k]}
    if has(g("science_codes")){parbreak();[#if ist{[Bilim Kod / Kodları:]}else{[Science Code / Codes:]} #g("science_codes")]}
    if has(g("page_count")){parbreak();[#if ist{[Sayfa Sayısı:]}else{[Page Number:]} #g("page_count")]}
    next()
  }
  abstract(abs-tr,true)
  abstract(abs-en,false)
  if has(s("body")){
    front([İÇİNDEKİLER])
    align(right,underline(strong[Sayfa]));v(12pt)
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context {
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==[Ek]{
        link(loc,it.indented([EK #numbering("A",counter(heading).at(loc).first()):],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
      }else if el.numbering!=none{link(loc,it.indented(it.prefix(),[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))}else{it}
    }
    outline(title:none,depth:5,indent:8mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);outline(title:none,target:target);next()}
  listing([ŞEKİL LİSTESİ],figure.where(kind:image))
  listing([TABLO LİSTESİ],figure.where(kind:table))
  if has(s("symbols")){front([SİMGELER DİZİNİ]);s("symbols");next()}
  if has(s("abbreviations")){front([KISALTMALAR DİZİNİ]);s("abbreviations");next()}
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front([ÖNSÖZ VE TEŞEKKÜR])
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())},supplement:[Bölüm])
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:lead)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display("1.");[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:5):set heading(numbering:none)
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #it.counter.display(it.numbering): #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  set quote(quotes:true)
  show quote:set text(font:("Arial",)+latin-sans,size:10pt,top-edge:10pt)
  show quote.where(block:true):it=>block(inset:(x:2em),{
    [“#it.body”]
    if it.attribution!=none{align(right,[— #it.attribution])}
  })
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,[GİRİŞ]);s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,[SONUÇ VE ÖNERİLER]);s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    {show heading:set text(size:14pt,weight:"bold");show heading.where(level:1):it=>it.body;heading(level:1,numbering:none,[KAYNAKLAR])}
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    {show heading:set text(size:36pt,weight:"bold");show heading.where(level:1):it=>align(center,it.body);v(1fr);heading(level:1,numbering:none,[EKLER]);v(1fr)};next()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Ek])
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context {if counter(heading).get().first()==1{text(size:14pt,top-edge:14pt,weight:"bold")[EKLER];parbreak();v(12pt)};[EK #counter(heading).display("A"): #it.body]}
    }
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if has(s("ethics-decision")){next();front([ETİK KURUL ONAYI]);s("ethics-decision")}
  if named and has(s("publications")){next();front([TEZDEN ÜRETİLMİŞ ESERLER]);s("publications")}
  if named and has(s("vita")){next();front([ÖZGEÇMİŞ]);s("vita")}
}
