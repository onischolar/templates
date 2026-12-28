#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{context{
    let figs=query(selector(figure.where(kind:table)).before(here()))
    if figs.len()>0{
      let f=figs.last()
      block(width:100%,align(center,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). #l([(devam ediyor).],[(continued).])]))
    }
  }},repeat-caption:false)
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let up(v,local:tr)=if local{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let hu(v)=if v.func()==text{up(v.text)}else{upper(v)}
  let phd=g("degree",d:"master")=="doctor"
  let deg=l(if phd{[Doktora Tezi]}else{[Yüksek Lisans Tezi]},if phd{[Ph. D. Thesis]}else{[M. Sc. Thesis]})
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let surname=priv("author_surname")
  let author=if has(a) and has(surname){
    let c=a.split(" ")
    if c.len()>1{c.slice(0,-1).join(" ")+" "+surname}else{a}
  }else if has(a) and a.split(" ").len()>1{let c=a.split(" ");c.slice(0,-1).join(" ")+" "+upper(c.last())}else{a}
  let advisor=priv("advisor")
  let coadvisor=priv("coadvisor")
  let jurors=priv("jury").split(";").map(str.trim).filter(has)
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let font=("Times New Roman",)+latin-serif
  let dep=g("department")
  let dept=if has(dep){l([#dep Anabilim Dalında],[Department of #dep])}
  let next()=pagebreak(weak:true)
  let university=l([Karabük Üniversitesi],[Karabuk University])
  let institute=l([Lisansüstü Eğitim Enstitüsü],[Institute of Graduate Programs])
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:40mm,bottom:50mm),numbering:none)
  set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  {
    set text(font:("Arial",)+latin-sans,size:18pt,top-edge:18pt,weight:"bold",hyphenate:false)
    set par(leading:2.7pt,spacing:2.7pt,justify:false)
    align(center,{
      image("assets/logo.png",width:47.7mm,alt:"Karabük University emblem")
      v(8mm)
      up(meta.title)
      v(1fr)
      if has(g("year")){g("year");parbreak()}
      up(if tr{if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}}else{if phd{"Ph. D. Thesis"}else{"M. Sc. Thesis"}})
      if has(dep){parbreak();up(dep)}
      v(1fr)
      if has(author){author;parbreak()}
      v(10mm)
      if has(advisor){l([Tez Danışmanı],[Thesis Advisor]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
    })
  }
  next()
  set page(margin:(left:40mm,right:25mm,y:50mm),numbering:none)
  {
    set text(weight:"bold",hyphenate:false)
    set par(leading:lead,spacing:lead,justify:false)
    align(center,{
      up(meta.title)
      v(1fr)
      if has(author){author;parbreak()}
      if has(advisor){l([Tez Danışmanı],[Thesis Advisor]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
      v(1fr)
      [T.C. \ #university \ #institute]
      if has(dept){parbreak();dept}
      parbreak()
      if tr{[#deg \ Olarak Hazırlanmıştır]}else{[Prepared as \ #deg]}
      v(1fr)
      l([KARABÜK],[KARABUK])
      if has(g("date")){parbreak();g("date")}
    })
  }
  next()
  counter(page).update(2)
  set page(margin:(left:40mm,right:25mm,top:30mm,bottom:25mm),numbering:"i",number-align:bottom+center,footer-descent:25mm - 15mm - fs)
  let front(c,listed:true)={
    v(20mm)
    show heading:set text(size:fs,top-edge:fs,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let signature(n,label:[])=if has(n){
    grid(columns:(1fr,45mm),align:left+bottom,column-gutter:6mm,
      block(width:100%,{label;if has(label){[ ]};n;v(5mm)}),
      block(width:100%,{line(length:100%,stroke:.5pt);v(3mm)}))
  }
  if named and (has(a) or has(advisor) or has(s("approval"))){
    {show heading:it=>[];heading(level:1,numbering:none,outlined:true,l([KABUL],[APPROVAL]))}
    v(20mm)
    if tr{[#author tarafından hazırlanan “#strong(up(meta.title))” başlıklı bu tezin #deg olarak uygun olduğunu onaylarım.]}
    else{[I certify that the thesis submitted by #author entitled “#strong(up(meta.title))” is adequate in scope and quality as a #deg.]}
    signature(advisor)
    if has(priv("advisor_department")){[#l([Tez Danışmanı],[Thesis Advisor]), #priv("advisor_department")]}
    signature(coadvisor)
    parbreak()
    if tr{[Bu çalışma, jürimiz tarafından #if g("decision",d:"unanimous")=="majority"{[oy çokluğu]}else{[oy birliği]} ile #dept #deg olarak kabul edilmiştir.]}
    else{[This thesis is accepted by the examining committee with #if g("decision",d:"unanimous")=="majority"{[a majority vote]}else{[a unanimous vote]} in #dept as a #deg.]}
    if has(priv("defense_date")){[ #priv("defense_date")]}
    if has(s("approval")){parbreak();s("approval")}
    if jurors.len()>0{
      grid(columns:(1fr,45mm),align:left+top,column-gutter:6mm,strong(l([Ünvanı, Adı SOYADI (Kurumu)],[Examining Committee Members (Institutions)])),strong(l([İmzası],[Signature])))
      for (i,j) in jurors.enumerate(){signature(j,label:if i==0{l([Başkan :],[Chairman:])}else{l([Üye :],[Member:])})}
    }
    parbreak()
    l([KBÜ Lisansüstü Eğitim Enstitüsü Yönetim Kurulu bu tez ile derecesini onamıştır.],[The Administrative Board of the Institute of Graduate Programs, Karabuk University, approves the degree awarded by this thesis.])
    signature(priv("director"))
    if has(priv("director")){l([Lisansüstü Eğitim Enstitüsü Müdürü],[Director of the Institute of Graduate Programs])}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    v(20mm)
    set text(style:"italic")
    set par(leading:single,spacing:single)
    if has(s("declaration")){s("declaration")}else{
      l([“Bu tezdeki tüm bilgilerin akademik kurallara ve etik ilkelere uygun olarak elde edildiğini ve sunulduğunu; ayrıca bu kuralların ve ilkelerin gerektirdiği şekilde, bu çalışmadan kaynaklanmayan bütün atıfları yaptığımı beyan ederim.”],[I declare that all information in this thesis was obtained and presented in accordance with academic rules and ethical principles, and that all sources not originating in this work have been cited.])
    }
    v(18mm)
    align(right,author)
    next()
  }
  let abstracts(c,local,title,keys)=if has(c){
    let ist=if local{tr}else{not tr}
    let t(x,y)=if ist{x}else{y}
    front(t([ÖZET],[ABSTRACT]))
    align(center,{
      set text(weight:"bold",lang:if ist{"tr"}else{"en"})
      set par(leading:lead,spacing:20.7pt,first-line-indent:0pt,justify:false)
      t(if phd{[Doktora Tezi]}else{[Yüksek Lisans Tezi]},if phd{[Ph. D. Thesis]}else{[M. Sc. Thesis]})
      if has(title){parbreak();up(title,local:ist)}
      if has(author){parbreak();author}
      parbreak()
      t([Karabük Üniversitesi \ Lisansüstü Eğitim Enstitüsü],[Karabük University \ Institute of Graduate Programs])
      let d=if local{dep}else{g("department_other")}
      if has(d){parbreak();t([#d Anabilim Dalı],[Department of #d])}
      if has(advisor){parbreak();t([Tez Danışmanı:],[Thesis Advisor:]);parbreak();advisor}
      if has(coadvisor){parbreak();coadvisor}
      let date=if local{g("date")}else{g("date_other")}
      if has(date) or has(s("body")){
        parbreak()
        if has(date){date}
        if has(s("body")){context [#if has(date){[, ]}#counter(page).final().first() #t([sayfa],[pages])]}
      }
    })
    set text(lang:if ist{"tr"}else{"en"})
    set par(leading:lead,spacing:20.7pt)
    c
    if has(keys) or has(g("science_code")){
      parbreak()
      if has(keys){[#strong(t([Anahtar Sözcükler :],[Key Word :])) #keys]}
      if has(g("science_code")){parbreak();[#strong(t([Bilim Kodu :],[Science Code :])) #g("science_code")]}
    }
    next()
  }
  let primary=s("abstract")
  let local=s(if tr{"abstract-tr"}else{"abstract-en"})
  let al=if has(primary) and has(local) and primary!=local{primary+parbreak()+local}else if has(primary){primary}else{local}
  let other=s(if tr{"abstract-en"}else{"abstract-tr"})
  if tr{abstracts(al,true,meta.title,g("keywords_list",d:()).join(", "));abstracts(other,false,g("title_other"),g("keywords_other"))}
  else{abstracts(other,false,g("title_other"),g("keywords_other"));abstracts(al,true,meta.title,g("keywords_list",d:()).join(", "))}
  if named and has(s("acknowledgements")){front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]));s("acknowledgements");next()}
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    align(right,l([Sayfa],[Page]))
    {
      set par(leading:lead,spacing:lead,first-line-indent:0pt)
      show outline.entry:e=>if e.element.func()==heading and e.level==1 and e.element.numbering!=none{
        context link(e.element.location(),block(width:100%,above:10pt,{
          let n=counter(heading).at(e.element.location()).first()
          let app=e.element.numbering=="A.1."
          let prefix=if app{l([EK AÇIKLAMALAR],[APPENDIX])}else{l([BÖLÜM],[CHAPTER])}
          [#prefix #if app{numbering("A",n)}else{n} #box(width:1fr,repeat[.]) #e.page()]
          parbreak()
          [#hu(e.element.body) #box(width:1fr,repeat[.]) #e.page()]
        }))
      }else{e}
      outline(title:none,depth:4,indent:5mm)
    }
    next()
  }
  let lists(c,target)=context if query(target).len()>0{
    front(c)
    align(right,l([Sayfa],[Page]))
    set par(leading:single,spacing:single)
    outline(title:none,target:target)
    next()
  }
  lists(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  lists(l([ÇİZELGELER DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([SİMGELER VE KISALTMALAR DİZİNİ],[LIST OF SYMBOLS AND ABBREVIATIONS]))
    s("symbols")
    if has(s("abbreviations")){parbreak();strong(l([KISALTMALAR],[ABBREVIATIONS]));parbreak();s("abbreviations")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center,footer-descent:25mm - 15mm - fs)
  set par(leading:lead,spacing:20.7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:fs,top-edge:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:20.7pt)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    v(20mm)
    align(center,context [#l([BÖLÜM],[CHAPTER]) #counter(heading).display("1")])
    parbreak()
    align(center,hu(it.body))
  }
  show heading.where(level:2):it=>block(width:100%,sticky:true,context [#counter(heading).display(it.numbering) #hu(it.body)])
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show figure:set block(above:20.7pt,below:20.7pt)
  show figure.caption:set text(size:fs,top-edge:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,below:if it.kind==table{6pt}else{0pt},{
    let tag=[#it.supplement #it.counter.display(it.numbering). ]
    let txt=[#tag#it.body#if it.body.func()!=text or not it.body.text.ends-with("."){[.]}]
    if measure(txt).width<=145mm{align(center,txt)}else{set par(hanging-indent:measure(tag).width);txt}
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set footnote(numbering:page-footnotes("1"))
  show footnote.entry:set text(font:font,size:fs,top-edge:fs)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show quote.where(block:true):it=>block(above:20.7pt,below:20.7pt,{
    set text(style:"italic")
    set par(first-line-indent:0pt,leading:single,spacing:single)
    [“#it.body”]
  })
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  for el in s("body").at("children",default:(s("body"),)){
    if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
    el
  }
  s("figures")
  s("tables")
  let ending(c)={next();front(c)}
  if has(s("bibliography")) or has(s("bib_manual")){
    ending(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:13.8pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      next()
      v(1fr)
      align(center,context [#l([EK AÇIKLAMALAR],[APPENDIX]) #counter(heading).display("A").])
      parbreak()
      align(center,hu(it.body))
      v(1fr)
      next()
    }
    show heading.where(level:2):it=>block(width:100%,sticky:true,context [#counter(heading).display(it.numbering) #hu(it.body)])
    set figure(numbering:n=>[#l([Ek],[Appendix]) #numbering("A.1",calc.max(counter(heading).get().first(),1),n)])
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if named and has(s("vita")){ending(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("vita")}
}
