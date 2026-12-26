#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={
    let v=meta.at(k,default:d)
    if v in (none,""){d}else{v}
  }
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let degree=get("degree",d:"phd")
  let awards=(
    phd:("PhD","Doctor of Philosophy"),
    mphil:("MPhil","Master of Philosophy"),
    mscr:("MScR","Master of Science by Research"),
    mar:("MAR","Master of Arts by Research"),
    professional:(get("award_abbreviation",d:"Professional Doctorate"),get("award_title",d:"Professional Doctorate"))
  )
  let award=awards.at(degree,default:awards.phd)
  let lead=if get("line_spacing",d:"onehalf")=="double"{15.6pt}else{8.7pt}
  let family=if get("body_font",d:"arial")=="serif"{latin-serif}else{("Arial",)+latin-sans}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:get("title"),author:names)
  set text(font:family,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25.4mm,numbering:none,number-align:center+bottom)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  let schoolmark()={
    set text(font:("Arial",)+latin-sans,size:20pt,weight:"bold")
    if get("cover_mark",d:"text")=="supplied" and has(s("cover-logo")){
      show image:set image(alt:"Coventry University mark supplied by the candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):f=>f.body
      box(s("cover-logo"))
    }else{[Coventry University]}
  }
  let cover(outer)=align(center,{
    set text(font:("Arial",)+latin-sans,size:14pt,weight:"bold")
    set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)
    v(if outer{110pt}else{135pt})
    if has(get("title")){
      text(size:24pt,get("title"))
      if has(get("subtitle")){parbreak();text(size:20pt,get("subtitle"))}
    }
    v(.7fr)
    if names.len()>0{
      [By]
      v(23pt)
      text(size:16pt,names.join(", "))
    }
    if outer{
      v(25pt)
      text(size:14pt,award.first())
    }else{
      v(46pt)
      text(size:14pt,style:"italic",[A thesis submitted in partial fulfilment of the University’s requirements for the Degree of #award.last()])
    }
    if has(get("submission_date")){v(35pt);text(size:14pt,get("submission_date"))}
    v(1fr)
    schoolmark()
    if not outer and has(get("collaborating_institution")){
      v(10pt)
      text(size:12pt,get("collaborating_institution"))
    }
    v(52pt)
  })
  if get("submission_stage",d:"first")=="first"{
    cover(true)
    jump()
    counter(page).update(1)
  }
  cover(false)
  jump()
  set page(numbering:"1",number-align:center+bottom)
  let front(title,body,listed:true)=if has(body){
    jump()
    set heading(numbering:none,outlined:listed)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(title)
    body
  }
  if named and has(s("ethical-approval")){
    show image:set image(alt:"Ethical approval certificate supplied by the candidate")
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):f=>f.body
    s("ethical-approval")
    jump()
  }else if named{
    let n=get("external_ethics_pages",d:"0")
    if n.match(regex("^[0-9]+$"))!=none and int(n)>0{
      counter(page).update(2+int(n))
    }
  }
  if named and has(s("declaration")){front([Declaration],s("declaration"))}
  if has(s("abstract")){front([Abstract],s("abstract"))}
  if named and has(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if named and has(s("contribution")){front([Statement of Contribution],s("contribution"))}
  if named and has(s("previous-submission")){front([Previously Submitted Work],s("previous-submission"))}
  if has(s("objectives")){front([Research Objectives],s("objectives"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([Table of Contents],{
      set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  counter(figure.where(kind:image)).update(0)
  context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(title,{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if has(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("ethical-application")){
    jump()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[])
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:lead+6pt,below:lead,sticky:true)
    show heading.where(level:1):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:4):set text(size:12pt,style:"italic")
    let render(c)={
      let nodes=if c.has("children"){c.children}else{(c,)}
      for x in nodes{
        if x.func()==heading and x.fields().at("depth",default:1)==1{jump()}
        x
      }
    }
    show figure.where(kind:image):set figure(numbering:"1")
    show figure.where(kind:table):set figure(numbering:"1")
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
    show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    set math.equation(numbering:"(1)")
    if has(s("body")){render(s("body"))}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:6pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
      render(s("appendix"))
    }
    if named and has(s("ethical-application")){
      jump()
      heading(numbering:none,[Ethical Approval Application])
      s("ethical-application")
    }
  }
}
