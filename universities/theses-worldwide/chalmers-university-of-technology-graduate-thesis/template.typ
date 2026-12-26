#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let a=meta.at(k,default:"")
    if a==none {""} else {a}
  }
  let sv=val("lang_code")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let bachelor=val("degree")=="bachelor"
  let duplex=val("print_layout")=="duplex"
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let university=tr([Chalmers tekniska högskola],[Chalmers University of Technology])
  let degree=if bachelor {tr([Examensarbete],[Bachelor’s thesis])} else {tr([Masterexamensarbete],[Master’s thesis])}
  let city=tr([Göteborg, Sverige],[Gothenburg, Sweden])
  let title=meta.title
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","bibliography","appendix").any(has)
  let ink=if bachelor {rgb("#83b738")} else {rgb("#65747b")}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:.4em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:if title in (none,[],"") {degree} else {title},author:names)
  set page(paper:"a4",margin:(top:8mm,bottom:20mm,left:20mm,right:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.5pt,spacing:10pt,first-line-indent:0pt)
  let art(k)={
    show figure:set figure(numbering:none,outlined:false)
    show figure:set block(above:0pt,below:0pt)
    show figure.caption:_=>none
    s(k)
  }
  let band(back:false)={
    set text(font:("Arial",)+latin-sans,size:9pt,fill:white)
    set par(justify:false,leading:2pt,spacing:1pt)
    move(dx:-12mm,block(width:194mm,height:29mm,fill:ink,inset:(left:15mm,right:5mm,y:5mm),align(left+horizon,{
      if back {
        if val("department")!="" {block(text(weight:"bold",upper(val("department"))))}
        block(upper(university))
        block([#city #val("year")])
        [www.chalmers.se]
      } else if has("cover-logo") {block(width:56mm,art("cover-logo"))}
      else {text(size:15pt,weight:"bold",[CHALMERS])}
    })))
    move(dx:-12mm,line(length:194mm,stroke:1pt+rgb("#a08068")))
  }
  {
    set text(font:("Arial",)+latin-sans,size:14pt)
    set par(justify:false,leading:2pt,spacing:4pt)
    band()
    if has("cover-photo") {v(15mm);art("cover-photo");v(9mm)} else {v(92mm)}
    block(text(size:30pt,weight:"bold",title))
    if val("subtitle")!="" {block(text(size:20pt,val("subtitle")))}
    block([#degree#if val("programme")!="" {tr([ inom ],[ in ]);val("programme")}])
    v(17mm)
    if names.len()>0 {block(text(size:16pt,upper(names.join("\n"))))}
    v(1fr)
    if val("department")!="" {block(text(size:9pt,fill:ink,weight:"bold",upper(val("department"))))}
    line(length:100%,stroke:.65pt+ink)
    block(text(size:9pt,upper(university)))
    block(text(size:9pt,[#city #val("year")]))
    text(size:9pt,[www.chalmers.se])
  }
  if work {
    if duplex {pagebreak(to:"odd")} else {pagebreak(weak:true)}
    set page(margin:(left:30mm,right:30mm,top:24mm,bottom:24mm),numbering:none)
    {
      set par(justify:false,leading:3pt,spacing:3pt)
      align(center,{
        if val("report_no")!="" {text(size:12pt,val("report_no"))} else {text(size:12pt,[#degree #val("year")])}
        v(49mm)
        block(width:100%,text(size:18pt,weight:"bold",title))
        if val("subtitle")!="" {block(text(size:12pt,val("subtitle")))}
        v(8mm)
        if names.len()>0 {block(text(size:12pt,upper(names.join("\n"))))}
        v(1fr)
        if val("department")!="" {block(val("department"))}
        if val("division")!="" {block(text(style:"italic",val("division")))}
        block(university)
        block([#city #val("year")])
      })
    }
    pagebreak(weak:true)
    set page(numbering:if sv and bachelor {none} else {"i"},footer:context if not (sv and bachelor) {align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display())})
    {
      set par(justify:false,leading:4pt,spacing:3pt)
      v(41mm)
      block(title)
      if val("subtitle")!="" {block(val("subtitle"))}
      if names.len()>0 {
        block(upper(names.join(", ")))
        v(12pt)
        block([© #upper(names.join(", "))#if val("year")!=""{[, #val("year")]}.])
      }
      if named and val("supervisor")!="" {v(12pt);block([#tr([Handledare],[Supervisor]): #val("supervisor")])}
      if named and val("examiner")!="" {block([#tr([Examinator],[Examiner]): #val("examiner")])}
      v(15pt)
      block([#degree #val("year")])
      if val("report_no")!="" {block(val("report_no"))}
      if val("department")!="" {block(val("department"))}
      if val("division")!="" {block(val("division"))}
      block(university)
      block([SE-412 96 Göteborg])
      [#tr([Telefon],[Telephone]) +46 31 772 1000]
      v(13pt)
      [Acknowledgements, dedications, and similar personal statements in this thesis, reflect the author’s own views.]
      v(1fr)
      if val("cover_credit")!="" {block([#tr([Omslag],[Cover]): #val("cover_credit")])}
      if val("printer")!="" {block(val("printer"))}
      [#city #val("year")]
    }
    pagebreak(weak:true)
    set page(numbering:if sv and bachelor {"I"} else {"i"},footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display()))
    if sv and bachelor {counter(page).update(1)}
    let jump()=pagebreak(weak:true)
    let front(k,label,body-lang:tr("sv","en"))=if has(k) {
      set text(lang:body-lang)
      heading(level:1,numbering:none,outlined:sv and bachelor,label)
      s(k)
      jump()
    }
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:14.5pt,below:14.5pt,sticky:true)
    show heading.where(level:1):set text(size:24pt)
    show heading.where(level:2):set text(size:17pt)
    show heading.where(level:3):set text(size:14pt)
    if has("abstract") or has("summary-other") {
      block(title)
      if val("subtitle")!="" {block(val("subtitle"))}
      if names.len()>0 {block(upper(names.join("\n")))}
      if val("department")!="" {block(val("department"))}
      block(university)
      if has("abstract") {
        heading(level:1,numbering:none,outlined:sv and bachelor,tr([Sammanfattning],[Abstract]))
        s("abstract")
        if meta.keywords.len()>0 {v(1fr);block([#tr([Nyckelord],[Keywords]): #meta.keywords])}
        jump()
      }
      if has("summary-other") {
        set text(lang:if sv {"en"} else {"sv"})
        if val("title_en")!="" {block(val("title_en"))}
        if names.len()>0 {block(upper(names.join("\n")))}
        if val("department_en")!="" {block(val("department_en"))} else if val("department")!="" {block(val("department"))}
        block(if sv {[Chalmers University of Technology]} else {[Chalmers tekniska högskola]})
        heading(level:1,numbering:none,outlined:sv and bachelor,if sv {[Abstract]} else {[Sammanfattning]})
        s("summary-other")
        if sv and val("keywords_en")!="" {v(1fr);block([Keywords: #val("keywords_en")])}
        jump()
      }
    }
    if not (sv and bachelor) {
      if named {front("acknowledgements",tr([Förord],[Acknowledgements]))}
      front("abbreviations",tr([Förkortningar],[List of Acronyms]))
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innehållsförteckning],[Contents]))
      outline(title:none,depth:4,indent:12pt)
      jump()
    }
    if sv and bachelor {
      if named {front("acknowledgements",[Förord])}
      front("abbreviations",[Begreppslista])
    }
    context if has("body") and query(figure.where(kind:image)).filter(f=>f.numbering!=none).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Figurförteckning],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
      jump()
    }
    context if has("body") and query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Tabellförteckning],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
      jump()
    }
    if duplex {
      set page(numbering:none,footer:none)
      pagebreak(to:"odd",weak:true)
    }
    set page(margin:(left:36mm,right:30mm,top:28mm,bottom:25mm),numbering:"1",footer:context align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display()))
    counter(page).update(1)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
    show figure:set block(above:14.5pt,below:14.5pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(justify:false,leading:3.5pt)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:11pt)
    show footnote.entry:set text(size:10pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {s("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:12pt,leading:2.5pt,entry-spacing:6pt,hanging-indent:15pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bilaga],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
    if duplex {
      pagebreak(weak:true)
      set page(numbering:none,footer:none,margin:(top:8mm,bottom:20mm,left:20mm,right:20mm))
      band(back:true)
    }
  }
}
