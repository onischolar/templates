#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(present)}
  let awards=(
    phd:"Doctor of Philosophy",mphil:"Master of Philosophy",
    msc:"Master of Science (by Research)",ma:"Master of Arts (by Research)",
    edd:"Doctor of Education",dclin:"Doctor of Clinical Science",
    dhsc:"Doctor of Health and Social Care",other:m("award_title",d:"Research Degree")
  )
  let degree=m("degree",d:"phd")
  let award=awards.at(degree,default:"Doctor of Philosophy")
  let short=(phd:"PhD",mphil:"MPhil",msc:"MSc (by Research)",ma:"MA (by Research)",edd:"EdD",dclin:"Doctor of Clinical Science",dhsc:"Doctor of Health and Social Care",other:award).at(degree,default:award)
  let lead=if m("line_spacing",d:"onehalf")=="double"{15.6pt}else{8.7pt}
  let family=if m("font",d:"arial")=="tahoma"{("Tahoma",)+latin-sans}else if m("font")=="calibri"{("Calibri",)+latin-sans}else{("Arial",)+latin-sans}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let scope=m("export_scope",d:"full")
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(left:40mm,right:15mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:family,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:if indent{(amount:.5in,all:true)}else{0pt})
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let front(title,body,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed)
    heading(title)
    body
  }
  if scope=="bound"{
    align(center,{
      set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
      if present(m("title")){text(size:24pt,m("title"))}
      v(1fr)
      if names.len()>0{text(size:24pt,names.join(", "));parbreak()}
      text(size:24pt,[#short #str(m("year"))])
      v(.1fr)
    })
    jump()
  }
  align(center,{
    set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
    if present(m("title")){m("title")}
    if present(m("subtitle")){parbreak();m("subtitle")}
    v(.27fr)
    if names.len()>0{names.join(", ")}
    v(.15fr)
    [A thesis submitted in partial fulfilment of the requirements of]
    linebreak()
    [Manchester Metropolitan University]
    linebreak()
    [for the degree of #award]
    v(.2fr)
    if present(m("department")){m("department");parbreak()}
    if present(m("faculty")){m("faculty");parbreak()}
    [Manchester Metropolitan University]
    if present(m("collaboration")){parbreak();[in collaboration with #m("collaboration")]}
    v(.13fr)
    if present(m("year")){str(m("year"))}
    v(.1fr)
  })
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
  jump()
  if present(s("abstract")){front([Abstract],s("abstract"))}
  if scope!="title_abstract"{
    if not meta.is_blind and present(s("declaration")){front([Declaration],s("declaration"))}
    if not meta.is_blind and present(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
    if not meta.is_blind and present(s("contribution")){front([Statement of Contribution],s("contribution"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false)
    }
    context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump()}
          x
        }
      }
      set figure(gap:6pt)
      show figure.where(kind:table):set figure(numbering:"1")
      show figure.where(kind:image):set figure(numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      set math.equation(numbering:"(1)")
      show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      if present(s("body")){output(s("body"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,if m("bib_heading",d:"references")=="bibliography"{[Bibliography]}else{[References]})
        render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
      }
      if present(s("appendix")){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
        output(s("appendix"))
      }
    }
  }
}
