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
    edd:"Doctor of Education",dmin:"Doctor of Ministry",other:m("award_title",d:"Research Degree")
  )
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let lead=if m("line_spacing",d:"onehalf")=="double"{15.6pt}else{8.7pt}
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let publication=m("publication_mode",d:"traditional")=="publication"
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(inside:30mm,outside:20mm,y:20mm),numbering:none)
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
    set text(font:("Arial",)+latin-sans,size:10.08pt)
    set par(leading:1.44pt,spacing:1.44pt,first-line-indent:0pt,justify:false)
    v(176pt)
    if present(m("title")){upper(m("title"))}
    if present(m("subtitle")){parbreak();m("subtitle")}
    v(91.9pt)
    if names.len()>0{
      [Submitted by]
      linebreak()
      names.join(", ")
      if present(m("academic_degrees")){[, #m("academic_degrees")]}
    }
    v(68.9pt)
    [A thesis submitted in #m("fulfilment",d:"total") fulfilment of the requirements of the degree of]
    linebreak()
    award
    v(69.1pt)
    if present(m("department")){m("department");parbreak()}
    if present(m("faculty")){m("faculty");parbreak()}
    v(34.3pt)
    [Australian Catholic University]
    v(23pt)
    if present(m("submission_date")){m("submission_date")}
  })
  set page(numbering:"1",number-align:top+right)
  counter(page).update(2)
  jump()
  if not meta.is_blind and (present(s("declaration")) or present(m("declaration_text")) or present(s("gen-ai-statement")) or present(s("contribution")) or present(m("rtp_statement"))){
    front([Statement of Authorship and Sources],{
      if present(s("declaration")){s("declaration")}else if present(m("declaration_text")){m("declaration_text")}
      if present(s("gen-ai-statement")){parbreak();s("gen-ai-statement")}
      if present(s("contribution")){parbreak();s("contribution")}
      if present(m("rtp_statement")){parbreak();m("rtp_statement")}
    })
  }
  if not meta.is_blind and present(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if not meta.is_blind and present(s("dedication")){front([Dedication],s("dedication"),listed:false)}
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
    if publication and not meta.is_blind and present(s("publications")){front([List of Publications],s("publications"))}
    if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
    if present(s("abstract")){front([Abstract],s("abstract"))}
    if present(s("body")) or present(s("bibliography")) or present(s("appendix")) or present(s("research-portfolio")) or present(s("publications")){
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
      if not publication and not meta.is_blind and present(s("publications")){front([Additional Publications and Presentations],s("publications"))}
      if publication and not meta.is_blind and present(s("research-portfolio")){front([Research Portfolio Appendix],s("research-portfolio"))}
      if not publication and not meta.is_blind and present(s("research-portfolio")) {
        block(width:100%,above:6pt,below:6pt,[The Research Portfolio Appendix is part of the PhD with Publication format. Choose Publication mode if that is your approved thesis format.])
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
