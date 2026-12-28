#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none or x==""{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let typ=m("thesis_type",d:"standard")
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"phd")
  let award=if degree=="phd"{"Doctor of Philosophy"}else if has(m("degree_title")){m("degree_title")}else if degree=="masters"{"Master by Research"}else if degree=="professional"{"Professional Doctorate"}else{""}
  let sp=if typ=="creative"{"1.5"}else{m("spacing",d:"1.5")}
  let lead=if sp=="2"{15.6pt}else if sp=="1"{1.8pt}else{8.7pt}
  let family=if m("font_family",d:"arial")=="serif"{latin-serif}else{("Arial",)+latin-sans}
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set text(font:family,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let next()=pagebreak(weak:true)
  let front(title,body,listed:true)={
    next()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:16pt,weight:"bold",upper(it.body))))
    heading(title)
    body
  }
  align(center,{
    if m("cover_logo")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"University of Southern Queensland")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      box(s("cover-logo"))
    }else{
      text(size:16pt,weight:"bold",[University of Southern Queensland])
    }
    v(55pt)
    if has(m("title")){text(size:18pt,weight:"bold",upper(m("title")))}
    if has(m("subtitle")){parbreak();text(size:18pt,weight:"bold",upper(m("subtitle")))}
    v(40pt)
    [A Thesis submitted by]
    v(35pt)
    if names.len()>0{names.join(", ")}
    if named and has(m("qualifications")){parbreak();m("qualifications")}
    v(35pt)
    [For the award of]
    v(24pt)
    award
    if has(m("submission_year")){v(25pt);str(m("submission_year"))}
  })
  next()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")){
    front([ABSTRACT],{
      set par(justify:false,first-line-indent:0pt)
      s("abstract")
    })
  }
  if named and has(s("declaration")){
    front(if typ=="creative"{[CERTIFICATION OF THESIS WITH CREATIVE WORK]}else{[CERTIFICATION OF THESIS]},{
      set par(first-line-indent:36pt)
      s("declaration")
      if has(m("declaration_date")){v(20pt);[Date: #m("declaration_date")]}
      if has(m("supervisor")) or has(m("associate_supervisor")){
        v(20pt)
        [Endorsed by:]
        if has(m("supervisor")){v(20pt);m("supervisor");parbreak();[Principal Supervisor]}
        if has(m("associate_supervisor")){v(20pt);m("associate_supervisor");parbreak();[Associate Supervisor]}
      }
    })
  }
  if named and typ!="standard" and has(s("contribution")){front([STATEMENT OF CONTRIBUTION],s("contribution"))}
  if named and typ=="standard" and has(s("contribution")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[The separate Statement of Contribution is not included in the standard thesis format. Select the publication or creative thesis format where applicable.]))}
  if named and (has(s("acknowledgements")) or m("rtp")=="yes"){
    front([ACKNOWLEDGEMENTS],{
      s("acknowledgements")
      if m("rtp")=="yes"{parbreak();[This research has been supported by the Australian Government Research Training Program Scholarship.]}
    })
  }
  if has(s("ai-disclosure")){front([ARTIFICIAL INTELLIGENCE DECLARATION],s("ai-disclosure"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([TABLE OF CONTENTS],{
      set text(size:12pt,weight:"regular")
      set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
      show outline.entry.where(level:1):it=>link(it.element.location(),it.indented(upper(it.prefix()),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    },listed:false)
  }
  next()
  counter(figure.where(kind:image)).update(0)
  context for (kind,label) in ((table,"LIST OF TABLES"),(image,"LIST OF FIGURES")){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(label,{
        set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      })
    }
  }
  if has(s("abbreviations")){front([ABBREVIATIONS],s("abbreviations"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    next()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set par(first-line-indent:(amount:36pt,all:true),spacing:lead)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[])
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(sticky:true,above:lead*2+12pt,below:lead)
    show heading.where(level:1):set text(size:16pt,weight:"bold")
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,upper(it)))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    set figure(gap:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      next()
      heading(numbering:none,[REFERENCES])
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt,hanging-indent:.5in)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
}
