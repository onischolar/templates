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
  let award=if m("degree",d:"phd")=="master"{"Master by Research"}else{"Doctor of Philosophy"}
  let lead=if m("line_spacing",d:"onehalf")=="double"{15.6pt}else if m("line_spacing")=="single"{1.8pt}else{8.7pt}
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:family,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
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
  align(center,{
    set text(font:("Calibri",)+latin-sans)
    set par(leading:5pt,spacing:10pt,first-line-indent:0pt,justify:false)
    v(181.2pt)
    text(size:34pt,weight:"bold")[Charles Darwin University]
    if present(m("title")){parbreak();text(size:30pt,weight:"light",m("title"))}
    if present(m("subtitle")){parbreak();text(size:18pt,m("subtitle"))}
    if names.len()>0{parbreak();v(9pt);text(size:16pt,weight:"light",names.join(", "))}
    if not meta.is_blind and present(m("academic_degrees")){parbreak();v(5.5pt);text(size:16pt,weight:"light",m("academic_degrees"))}
    parbreak()
    v(5.6pt)
    text(size:14pt,style:"italic",weight:"light",{
      [A thesis submitted for the degree of #award]
      linebreak()
      [at]
      linebreak()
      [Charles Darwin University#if present(m("year")){[ in #str(m("year"))]}]
    })
    v(1fr)
    if m("cover_logo",d:"none")=="provided" and present(s("cover-logo")){
      show image:set image(alt:"Charles Darwin University mark supplied by the candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      align(right,box(s("cover-logo")))
    }
  })
  set page(numbering:"i",number-align:center+bottom)
  counter(page).update(1)
  jump()
  if not meta.is_blind and present(s("declaration")){front([Statement of Originality],s("declaration"))}
  if not meta.is_blind and (present(s("acknowledgements")) or present(m("rtp_statement")) or present(s("gen-ai-statement"))){
    front([Acknowledgements],{
      if present(s("acknowledgements")){s("acknowledgements")}
      if present(m("rtp_statement")){parbreak();m("rtp_statement")}
      if present(s("gen-ai-statement")){parbreak();heading(level:2,numbering:none,outlined:false)[Use of Generative AI];s("gen-ai-statement")}
    })
  }
  if present(s("abstract")){front([Abstract],s("abstract"))}
  {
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
    if present(s("abbreviations")){front([Abbreviations and Acronyms],s("abbreviations"))}
    if present(s("glossary")){front([Glossary],s("glossary"))}
    if present(s("ethics-statement")){front([Ethical Clearance Statement],s("ethics-statement"))}
    if present(s("data-availability")){front([Data Availability Statement],s("data-availability"))}
    if not meta.is_blind and present(s("publications")){front([List of Publications or Contributions During Candidature],s("publications"))}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")){
      jump()
      counter(page).update(1)
      set page(numbering:"1",number-align:center+bottom)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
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
