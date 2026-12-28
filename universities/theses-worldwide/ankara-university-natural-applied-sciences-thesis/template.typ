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
  let deg=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let en-deg=if doctor{[DOCTOR OF PHILOSOPHY]}else{[MASTER OF SCIENCE]}
  let dep=g("department")
  let adv=pv("advisor")
  let co=pv("coadvisor")
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let single=1.8pt
  let lead=8.7pt
  let foot(n)=context align(center,counter(page).display(n))
  let join(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,l([(devam)],[(continued)]),l([(devam)],[(continued)])),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:20mm,y:30mm),numbering:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(x)=if has(x){x;parbreak()}
  let front(t,outline:true)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:13.8pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(numbering:none,outlined:outline,t)
    v(13.8pt)
  }
  align(center,{
    set text(weight:"bold",size:12pt,top-edge:12pt)
    if tr{
      [ANKARA ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
      v(1fr)
      row(if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]})
      v(1fr)
      row(up(meta.title))
      v(1fr)
      row(author)
      v(1fr)
      if has(dep){row([#up(dep) ANABİLİM DALI])}
    }else{
      row(upper(meta.title))
      v(1fr)
      [A THESIS SUBMITTED TO \ THE GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES \ OF \ ANKARA UNIVERSITY]
      v(1fr)
      row([by])
      row(author)
      v(1fr)
      [IN PARTIAL FULFILMENT OF THE REQUIREMENTS \ FOR THE DEGREE OF \ #en-deg #if has(dep){[IN \ #upper(dep)]}]
    }
    v(1fr)
    row([ANKARA])
    row(g("year"))
    row(l([Her hakkı saklıdır],[All rights reserved]))
  })
  next()
  if named and (has(author) or has(s("approval")) or has(adv)){
    front(l([TEZ ONAYI],[THESIS APPROVAL]),outline:false)
    set par(first-line-indent:0pt,leading:single,spacing:8pt,justify:true)
    if tr{[#author tarafından hazırlanan “#meta.title” başlıklı tez #if has(pv("defense_date")){[#pv("defense_date") tarihinde]} aşağıdaki jüri tarafından Ankara Üniversitesi Fen Bilimleri Enstitüsü #if has(dep){[#dep Anabilim Dalı’nda]} #deg olarak kabul edilmiştir.]}
    else{[The thesis entitled “#meta.title” prepared by #author has been approved for the degree of #en-deg #if has(dep){[in #dep]} by the examining committee. #pv("defense_date")]}
    if has(s("approval")){parbreak();s("approval")}
    let sig(role,name,org:"")=if has(name){
      v(5mm)
      grid(columns:(30mm,1fr,31mm),align:left+bottom,role,[#name#if has(org){linebreak();org}],line(length:31mm,stroke:.5pt))
    }
    sig(l([Danışman:],[Supervisor:]),adv,org:pv("advisor_affiliation"))
    sig(l([Eş Danışman:],[Co-Supervisor:]),co,org:pv("coadvisor_affiliation"))
    if jury.len()>0 or has(pv("jury_chair")){parbreak();strong(l([Jüri Üyeleri:],[Examining Committee Members:]))}
    if has(pv("jury_chair")){
      let p=pv("jury_chair").split("|").map(str.trim)
      sig(l([Başkan:],[Chair:]),p.first(),org:p.slice(1).join(", "))
    }
    for j in jury{
      let p=j.split("|").map(str.trim)
      sig(l([Üye:],[Member:]),p.first(),org:p.slice(1).join(", "))
    }
    v(6mm)
    l([Yukarıdaki sonucu onaylarım.],[This thesis has been approved by the Graduate School.])
    if has(pv("director")){v(9mm);align(right,[#pv("director") \ #l([Enstitü Müdürü],[Director of the Graduate School of Natural and Applied Sciences])])}
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:foot("i"))
  if named and (has(author) or has(s("declaration"))){
    front(l([ETİK],[ETHIC]))
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    l([Ankara Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına uygun olarak hazırladığım bu tez içindeki bütün bilgilerin doğru ve tam olduğunu, bilgilerin üretilmesi aşamasında bilimsel etiğe uygun davrandığımı, yararlandığım bütün kaynakları atıf yaparak belirttiğimi beyan ederim.],[I declare that all the information in this thesis, which I have prepared in accordance with the thesis writing rules of Ankara University Graduate School of Natural and Applied Sciences, is correct and complete, that I have acted in accordance with scientific ethics during the production of information, and that I have cited all the sources I have used.])
    if has(s("declaration")){parbreak();s("declaration")}
    v(12mm)
    align(right,[#pv("defense_date") \ #author \ #v(12mm) #line(length:40mm)])
    next()
  }
  let at=if tr{join(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let ae=if tr{s("abstract-en")}else{join(s("abstract"),s("abstract-en"))}
  let abs(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      row(if ist{deg}else if doctor{[PhD]}else{[Master’s Thesis]})
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{upper(ti.replace("i","İ").replace("ı","I"))}else{upper(ti)}))}
      v(8pt)
      row(author)
      row(if ist{[Ankara Üniversitesi \ Fen Bilimleri Enstitüsü]}else{[Ankara University \ Graduate School of Natural and Applied Sciences]})
      let dn=if ist==tr{dep}else{g("department_other")}
      if has(dn){row(if ist{[#dn Anabilim Dalı]}else{[Department of #dn]})}
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[Eş Danışman:]}else{[Co Supervisor:]} #co])}
    })
    v(13.8pt)
    set par(justify:true,leading:single,spacing:13.8pt)
    c;parbreak()
    let date=if ist==tr{g("date")}else{g("date_other")}
    if has(date) or has(g("page_count")){align(right,[#date #if has(g("page_count")){[, #g("page_count") #if ist{[sayfa]}else{[pages]}]}]);parbreak()}
    let kw=if ist==tr{meta.keywords_list.join(", ")}else{g("keywords_other")}
    if has(kw){[#strong(if ist{[Anahtar Kelimeler:]}else{[Key Words:]}) #kw]}
    next()
  }
  if tr{abs(at,true);abs(ae,false)}else{abs(ae,false);abs(at,true)}
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front(l([ÖNSÖZ VE TEŞEKKÜR],[FOREWORD AND ACKNOWLEDGEMENTS]))
    set par(justify:true,leading:lead,spacing:20.7pt)
    s("preface");if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    align(right,[#author \ #g("date")])
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]),outline:false)
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):it=>context{
      let el=it.element
      if el.numbering!=none{
        let loc=el.location()
        let n=counter(heading).at(loc)
        let appendix=el.supplement==l([Ek],[Appendix])
        let prefix=if appendix{[#l([EK],[APPENDIX]) #numbering("1",n.first())]}else{numbering(el.numbering,..n)}
        let t=if appendix{el.body}else if el.body.func()==text{up(el.body.text)}else{upper(el.body)}
        link(loc,it.indented(prefix,[#t #box(width:1fr,repeat[.]) #it.page()]))
      }else{it}
    }
    outline(title:none,depth:3,indent:5mm)
    next()
  }
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([KISALTMALAR VE SİMGELER DİZİNİ],[ABBREVIATIONS AND SYMBOLS]))
    s("symbols");if has(s("abbreviations")){parbreak();s("abbreviations")}
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:single,spacing:single);outline(title:none,target:target);next()}
  listing(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([ÇİZELGELER DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"),margin:(inside:40mm,outside:20mm,y:30mm))
  set par(first-line-indent:0pt,leading:lead,spacing:27.6pt,justify:true)
  set heading(numbering:"1.1",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:27.6pt)
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display("1");[. ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:4):set heading(numbering:none)
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:13.8pt)
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#it.supplement #it.counter.display(it.numbering) #it.body]))
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show math.equation:set block(above:13.8pt,below:13.8pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  s("body");s("figures");s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:13.8pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    context{
      let hs=query(heading.where(supplement:l([Ek],[Appendix]),level:1))
      if hs.len()>1{
        front(l([EKLER],[APPENDICES]))
        v(1fr)
        for (i,h) in hs.enumerate(){[#l([EK],[APPENDIX]) #(i+1) #h.body];parbreak()}
        v(1fr);next()
      }
    }
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([EK],[APPENDIX]) #counter(heading).display("1") #it.body]
    }
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and (has(s("vita")) or has(s("publications"))){
    next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));set par(leading:single,spacing:single)
    s("vita");if has(s("publications")){parbreak();strong(l([Yayınlar],[Publications]));parbreak();s("publications")}
  }
}
