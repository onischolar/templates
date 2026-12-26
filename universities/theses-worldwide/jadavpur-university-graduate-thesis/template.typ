#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let exists(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let guide = if named {val("supervisor")} else {""}
  let co = if named {val("co_supervisor")} else {""}
  let title = meta.title
  let degree = val("degree",default:"Engineering")
  let reg = val("registration_date")
  let department = val("department")
  let year = val("year")
  let idx = val("index")
  let faculty = [Faculty Council of Engineering & Technology]
  let have = exists(slot("body")) or exists(slot("appendix")) or exists(slot("abstract")) or exists(slot("bibliography"))
  set document(title:if exists(title){title}else{[Doctoral Thesis]},author:if exists(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:1in,header-ascent:10pt,footer-descent:10pt,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:8.7pt,spacing:8.7pt)
  let centered(body,size:16pt,bold:true) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  {
    set par(leading:11.6pt,spacing:11.6pt,justify:false,first-line-indent:0pt)
    centered(title,size:22pt)
    v(1fr)
    centered([Thesis submitted])
    if exists(candidate){
      centered([by])
      centered(candidate,size:18pt)
    }
    v(1fr)
    centered([Doctor of Philosophy (#degree)])
    v(1fr)
    if exists(department){centered(department)}
    centered(faculty)
    centered([Jadavpur University])
    centered([Kolkata, India])
    if exists(year){centered(year,size:18pt)}
  }
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold",top-edge:14pt)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      v(8pt)
      body
    }
  }
  let signature(person,role,detail) = {
    line(length:48mm,stroke:.5pt)
    linebreak()
    role
    if exists(person){linebreak();person}
    if exists(detail){linebreak();detail}
    if exists(val("sign_date")){linebreak();val("sign_date")}
  }
  let supervisors() = {
    v(20mm)
    grid(columns:if exists(co){(1fr,1fr)}else{(1fr,)},column-gutter:10mm,align:left+top,
      signature(guide,[Signature of the Supervisor with date and seal],val("supervisor_details")),
      ..if exists(co){(signature(co,[Signature of the Co-supervisor with date and seal],val("co_supervisor_details")),)}else{()})
  }
  if named and exists(candidate){
    if exists(idx) or exists(guide) or exists(slot("publications")){
      pagebreak(weak:true)
      if exists(idx){align(right,strong([INDEX NO. #idx]))}
      v(10mm)
      centered(title,size:18pt)
      if exists(guide){v(8mm);centered([Under the guidance of],size:12pt,bold:false);centered(guide,size:12pt);if exists(val("supervisor_details")){centered(val("supervisor_details"),size:12pt)}}
      if exists(co){centered([and],size:12pt,bold:false);centered(co,size:12pt);if exists(val("co_supervisor_details")){centered(val("co_supervisor_details"),size:12pt)}}
      if exists(slot("publications")){
        v(10mm)
        strong[ List of Publications: ]
        slot("publications")
      }
    }
    front([Statement of Originality],{
      if exists(slot("declaration")){slot("declaration")}else{
        [I, #candidate#if exists(reg){[, registered on #reg]}, declare that #if exists(title){[the thesis entitled #strong(title)]}else{[this thesis]} contains literature review and my original research carried out as part of my doctoral studies. I have followed applicable academic and ethical rules and acknowledged material not original to this work.]
        parbreak()
        [I have checked the thesis under the University’s policy on anti-plagiarism.#if exists(val("similarity")){[ The similarity reported by the approved software is #val("similarity").]}]
      }
      v(17mm)
      signature(candidate,[Signature of Candidate],none)
      v(8mm)
      [Certified by Supervisor(s):]
      supervisors()
    })
    front([CERTIFICATE FROM THE SUPERVISORS],{
      if exists(slot("certificate")){slot("certificate")}else{
        [This is to certify that #if exists(title){[the thesis entitled #strong(title)]}else{[this thesis]}, submitted by #candidate#if exists(reg){[, registered on #reg]}, for the degree of Doctor of Philosophy (#degree) at Jadavpur University, is based on the candidate’s own work#if exists(guide){[ under the supervision of #guide#if exists(co){[ and #co]}]}. The thesis or any part of it has not previously been submitted for any degree, diploma or other academic award.]
      }
      supervisors()
    })
    if exists(slot("acknowledgements")){front([Acknowledgement],slot("acknowledgements"))}
  }
  if have{
    front([Contents],{
      context{
        if query(heading.where(outlined:true)).len()>0{
          align(right,strong([Page No.]))
          if named and exists(candidate){
            strong[Statement of Originality]
            parbreak()
            strong[Certificate from the Supervisors]
            parbreak()
            if exists(slot("acknowledgements")){strong[Acknowledgements];parbreak()}
          }
          strong[Contents]
          parbreak()
          show outline.entry.where(level:1):set text(weight:"bold")
          show outline.entry:set outline.entry(fill:none)
          outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
        }
      }
    })
  }
  if have{pagebreak(weak:true);counter(page).update(1)}
  let frontfolio = context align(center,counter(page).display("i"))
  set page(numbering:if have{"i"}else{none},footer:if have{frontfolio}else{none})
  if exists(slot("abstract")){
    front([Abstract],{
      set par(first-line-indent:28pt,justify:true,leading:7pt,spacing:7pt)
      slot("abstract")
      if exists(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    },outlined:true)
  }
  if have{
    context{
      if query(figure.where(kind:image)).len()>0{front([List of Figures],outline(title:none,target:figure.where(kind:image)),outlined:true)}
      if query(figure.where(kind:table)).len()>0{front([List of Tables],outline(title:none,target:figure.where(kind:table)),outlined:true)}
    }
    if exists(slot("abbreviations")) or exists(slot("symbols")){
      front([List of Abbreviations],{
        if exists(slot("abbreviations")){slot("abbreviations")}
        if exists(slot("symbols")){parbreak();slot("symbols")}
      },outlined:true)
    }
  }
  if have{pagebreak(weak:true);counter(page).update(1)}
  let running = if exists(val("short_title")){val("short_title")}else{[Jadavpur University]}
  let head = context {
    set text(font:latin-sans,size:10pt)
    let current = query(heading.where(level:1,outlined:true)).filter(x=>x.location().page()<=here().page())
    let h = if current.len()>0{current.last().body}else{running}
    grid(columns:(1fr,auto),column-gutter:8pt,align:left+top,
      if calc.odd(counter(page).get().first()){h}else{running},year)
    line(length:100%,stroke:.4pt)
  }
  let bodyfolio = context {
    set text(font:latin-sans,size:10pt)
    line(length:100%,stroke:.4pt)
    align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))
  }
  set page(numbering:if have{"1"}else{none},header:if have{head}else{none},footer:if have{bodyfolio}else{none})
  set text(size:11pt,top-edge:11pt)
  set par(first-line-indent:28pt,justify:true,leading:8pt,spacing:8pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading:set text(size:12pt,top-edge:11pt,weight:"bold")
  show heading.where(level:2):set block(above:19pt,below:19pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,style:"italic")
  let chapter(it,appendix:false) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centered([#if appendix{[Appendix]}else{[Chapter]} #counter(heading).display(if appendix{"A"}else{"1"})],size:13pt)
    v(13.4pt)
    align(left,text(size:13pt,weight:"bold",it.body))
    v(11.2pt)
  }
  if exists(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if exists(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if exists(slot("bibliography")){
    front([References],{
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      render-bib(slot("bibliography"),hanging-indent:28pt)
    },outlined:true)
  }
  if have and named and exists(candidate){
    v(12mm)
    align(right,block(sticky:true,signature(candidate,[Signature of Candidate],none)))
  }
}
