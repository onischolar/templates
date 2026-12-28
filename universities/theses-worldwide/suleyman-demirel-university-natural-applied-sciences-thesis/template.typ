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
  let dep=g("department")
  let adv=pv("advisor")
  let co=pv("coadvisor")
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let duke=g("printing",d:"single")=="duplex"
  let f=if g("font_choice",d:"times")=="arial"{("Arial",)+latin-sans}else{latin-serif}
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let degree(ist)=if ist{if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}}else{if doctor{[THE DEGREE OF DOCTOR OF PHILOSOPHY]}else{[THE DEGREE OF MASTER OF SCIENCE]}}
  let next()=pagebreak(weak:true)
  let chapterbreak()=if duke{pagebreak(to:"odd",weak:true)}else{next()}
  let foot(n)=context align(center,text(size:11pt,top-edge:11pt,counter(page).display(n)))
  let single=1.8pt
  let lead=8.7pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,l([(Devam)],[(Continued)]),l([(Devam)],[(Continued)])),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  set text(font:f,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outline:true)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,above:0pt,below:13.8pt,sticky:true)
    show heading.where(level:1):it=>align(center,it.body)
    heading(numbering:none,outlined:outline,t)
  }
  let cover()={
    align(center,{
      text(size:14pt,top-edge:14pt,weight:"bold",l([T.C. \ SÜLEYMAN DEMİREL ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ],[T.C. \ SÜLEYMAN DEMİREL UNIVERSITY \ GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES]))
      v(1fr)
      text(size:14pt,top-edge:14pt,weight:"bold",up(meta.title))
      v(1fr)
      row(strong(author))
      v(1fr)
      if has(adv){row(l([Danışman],[Supervisor]));row(adv)}
      if has(co){v(6pt);row(l([II. Danışman],[Co-Supervisor]));row(co)}
      v(1fr)
      row(strong(degree(tr)))
      if has(dep){row(strong(if tr{[#up(dep) ANABİLİM DALI]}else{[DEPARTMENT OF #upper(dep)]}))}
      v(1fr)
      row(strong(l([ISPARTA],[ISPARTA])+if has(g("year")){[ – #g("year")]}))
    })
  }
  if g("export_mode",d:"complete")=="complete"{cover();next()}
  cover();next()
  if named and (has(author) or has(g("year"))){
    align(center+horizon,[© #g("year") #if has(author){[\[#author\]]}])
    next()
  }
  if named and (has(author) or has(s("approval")) or has(adv)){
    front(l([TEZ ONAYI],[APPROVAL OF THE THESIS]),outline:false)
    set par(leading:single,spacing:13.8pt,justify:true)
    if tr{[#author tarafından hazırlanan “#meta.title” adlı tez çalışması, #if has(g("defense_date")){[#pv("defense_date") tarihinde]} aşağıdaki jüri üyeleri önünde Süleyman Demirel Üniversitesi Fen Bilimleri Enstitüsü #if has(dep){[#dep Anabilim Dalı’nda]} #degree(tr) olarak kabul edilmiştir.]}
    else{[“#meta.title” submitted by #author in partial fulfillment of the requirements for the #degree(tr) at Süleyman Demirel University#if has(dep){[, Department of #dep]}, has been approved by the following committee. #pv("defense_date")]}
    if has(s("approval")){s("approval");parbreak()}
    let sig(role,name,org:"")=if has(name){
      v(6mm)
      grid(columns:(30mm,1fr,28mm),align:left+bottom,role,[#name #if has(org){linebreak();org}],line(length:28mm,stroke:.5pt))
    }
    sig(l([Danışman],[Supervisor]),adv,org:pv("advisor_affiliation"))
    if not doctor{sig(l([II. Danışman],[Co-Supervisor]),co)}
    for j in jury{sig(l([Jüri Üyesi],[Committee Member]),j)}
    sig(l([Enstitü Müdürü],[Director]),pv("director"))
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front(l([TAAHHÜTNAME],[DECLARATION]),outline:false)
    set par(justify:true,spacing:13.8pt)
    l([Bu tezin akademik ve etik kurallara uygun olarak yazıldığını ve kullanılan tüm literatür bilgilerinin referans gösterilerek tezde yer aldığını beyan ederim.],[I declare that this thesis has been written in accordance with academic and ethical rules and that all literature used has been cited in the thesis.])
    if has(s("declaration")){parbreak();s("declaration")}
    v(12mm)
    align(right,[#author \ #v(10mm) #line(length:35mm)])
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:foot("i"),margin:if duke{(inside:40mm,outside:25mm,y:25mm)}else{(left:40mm,right:25mm,y:25mm)})
  if has(s("body")){
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]))
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):it=>context{
      let el=it.element
      if el.numbering!=none{
        let loc=el.location()
        let n=counter(heading).at(loc)
        let appendix=el.supplement==l([Ek],[Appendix])
        let prefix=if appendix{[#l([EK],[APPENDIX]) #numbering("A",n.first()):]}else{numbering(el.numbering,..n)}
        let ht=if appendix{el.body}else if el.body.func()==text{up(el.body.text)}else{upper(el.body)}
        link(loc,it.indented(prefix,[#ht #box(width:1fr,repeat[.]) #it.page()]))
      }else{it}
    }
    outline(title:none,depth:4,indent:5mm)
    next()
  }
  let main=s("abstract")
  let join(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let at=if tr{join(main,s("abstract-tr"))}else{s("abstract-tr")}
  let ae=if tr{s("abstract-en")}else{join(main,s("abstract-en"))}
  let abs(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      row(strong(degree(ist)))
      let title=if ist==tr{meta.title}else{g("title_other")}
      row(strong(if ist{upper(title.replace("i","İ").replace("ı","I"))}else{upper(title)}))
      v(13.8pt)
      row(author)
      row(if ist{[Süleyman Demirel Üniversitesi \ Fen Bilimleri Enstitüsü]}else{[Süleyman Demirel University \ Graduate School of Natural and Applied Sciences]})
      row(if ist==tr{dep}else{g("department_other")})
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[II. Danışman:]}else{[Co-Supervisor:]} #co])}
    })
    v(27.6pt)
    set par(justify:true,leading:single,spacing:15.6pt)
    c
    let k=if ist==tr{meta.keywords_list.join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    if has(g("year")) or has(g("page_count")){parbreak();[#g("year") #if has(g("page_count")){[, #g("page_count") #if ist{[sayfa]}else{[pages]}]}]}
    next()
  }
  if tr{abs(at,true);abs(ae,false)}else{abs(ae,false);abs(at,true)}
  if named and (has(s("acknowledgements")) or has(s("preface")) or has(pv("funding"))){
    front(l([TEŞEKKÜR],[ACKNOWLEDGMENTS]))
    s("preface");if has(s("acknowledgements")){parbreak();s("acknowledgements")};if has(pv("funding")){parbreak();pv("funding")}
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:single,spacing:single);outline(title:none,target:target);next()}
  listing(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([ÇİZELGELER DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([SİMGELER VE KISALTMALAR DİZİNİ],[LIST OF SYMBOLS AND ABBREVIATIONS]))
    s("symbols");if has(s("abbreviations")){parbreak();s("abbreviations")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:0pt,leading:lead,spacing:29.4pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:29.4pt,below:29.4pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):it=>{
    chapterbreak()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:13.8pt)
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:13.8pt,below:13.8pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,grid(columns:(auto,),align:left,[#it.supplement #it.counter.display(it.numbering). #it.body])))
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show math.equation:set align(left)
  show math.equation:set block(above:13.8pt,below:13.8pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  s("body");s("figures");s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    chapterbreak();front(l([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:15.6pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    chapterbreak()
    front(l([EKLER],[APPENDICES]))
    let heads=s("appendix").at("children",default:(s("appendix"),)).filter(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    set par(leading:single,spacing:15.6pt)
    for (i,h) in heads.enumerate(){
      [#l([EK],[APPENDIX]) #numbering("A",i+1). #h.body]
      parbreak()
    }
    set par(leading:single,spacing:13.8pt)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>{
      chapterbreak()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([EK],[APPENDIX]) #counter(heading).display("A"): #it.body]
    }
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and has(s("ethics-decision")){chapterbreak();front(l([ETİK KURUL ONAYI],[ETHICS APPROVAL]));s("ethics-decision")}
  if named and (has(s("vita")) or has(s("publications"))){
    chapterbreak();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));set par(leading:single,spacing:single);s("vita")
    if has(s("publications")){parbreak();strong(l([Yayınlar],[Publications]));parbreak();s("publications")}
  }
}
