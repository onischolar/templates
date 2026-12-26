#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let val(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none {d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(a=>a not in (none,""))}
  let author=names.join(linebreak())
  let title=val("title")
  let committee=if meta.is_blind{()}else{str(val("committee")).split("\n").filter(x=>x!="")}
  let typ=val("document_kind",d:"thesis")
  let kind=if typ=="project"{[Project]}else if typ=="dissertation"{[Dissertation]}else{[Thesis]}
  let content-present=("body","abstract","acknowledgements","bibliography","appendix","dedication","preface","copyright","vita").any(has)
  set document(title:if title in ("",[],none){[Graduate Thesis]}else{title},author:names)
  show: oni-academic-defaults
  let lead=15.6pt
  let single=1.8pt
  let folio(fmt)=context counter(page).display(fmt)
  let appendix-items(c)=if c.has("children"){c.children.map(appendix-items).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-count=if has("appendix"){appendix-items(s("appendix")).filter(is-top).len()}else{0}
  let appendix-name(c)={
    let parts=c.at("children",default:(c,))
    if parts.len()>=2 and parts.first().func()==text and lower(parts.first().text)=="appendix" and parts.at(1)==[:]{parts.slice(if parts.len()>2 and parts.at(2)==[ ]{3}else{2}).join()}
    else if c.func()==text and c.has("text"){text(c.text.replace(regex("(?i)^appendix( [a-z])?:\\s*"),""))}
    else{c}
  }
  set table(align:left+top)
  show table:set par(leading:single,spacing:single,justify:false,first-line-indent:0pt)
  show figure.caption:set par(leading:single,spacing:single,justify:false,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:single,spacing:single)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(leading:single,first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:lead+12pt,below:lead)

  set page(paper:"us-letter",margin:(left:if val("binding")=="bound"{1.5in}else{1in},right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:(amount:.5in,all:true))
  let centered(c)=block(width:100%,align(center,c))
  let place-name=if val("origin")!=""{val("origin")}else{[Highland Heights, Kentucky]}
  if has("abstract"){
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      v(1.8in)
      centered([ABSTRACT OF #upper(kind)])
      v(.7in)
      centered(upper(title))
      v(2*12pt)
      s("abstract")
      v(1fr)
      if names.len()>0{centered(author)}
      if val("graduation")!=""{centered(val("graduation"))}
      v(.3in)
    }
    pagebreak(weak:true)
  }
  if content-present and (title not in ("",[],none) or names.len()>0 or committee.len()>0){
    {
      set par(first-line-indent:0pt,leading:lead,spacing:single)
      v(2.9in)
      centered(upper(title))
      v(lead)
      if names.len()>0{centered([By]);centered(author)}
      v(1fr)
      if committee.len()>0{for m in committee{centered(m)}}
      v(.2in)
    }
    pagebreak(weak:true)
  }
  {
    set par(first-line-indent:0pt,leading:lead,spacing:single)
    v(1.8in)
    centered(upper(title))
    v(.45in)
    centered(line(length:1.8in,stroke:.5pt))
    centered(kind)
    centered(line(length:1.8in,stroke:.5pt))
    v(lead)
    centered([A #kind submitted in partial fulfillment of the requirements for the degree of])
    if val("degree_name")!=""{centered(val("degree_name"))}
    centered([at Northern Kentucky University])
    v(1fr)
    if names.len()>0 {centered([By]);centered(author)}
    centered(place-name)
    if val("director")!="" and not meta.is_blind{v(10pt);centered([Director: #val("director")])}
    if val("director_title")!="" and not meta.is_blind{centered(val("director_title"))}
    v(10pt)
    centered(place-name)
    if val("year")!=""{v(10pt);centered(val("year"))}
  }
  if content-present{
    if has("copyright"){pagebreak(weak:true);v(1fr);centered(s("copyright"));v(1fr)}
    if has("repository_license"){pagebreak(weak:true);s("repository_license")}
    pagebreak(weak:true)
    set page(numbering:"i",footer:align(center,folio("i")),footer-descent:50%)
    counter(page).update(3)
    let major(l,c,listed:true)={
      {
        show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(numbering:none,outlined:listed,l)
      }
      c
      pagebreak(weak:true)
    }
    if has("acknowledgements") and not meta.is_blind{major([ACKNOWLEDGMENTS],s("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry.where(level:1):set block(above:lead,below:2pt)
      outline(title:none,depth:3,indent:.5in)
    },listed:false)
    for (k,l) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context if query(figure.where(kind:k,outlined:true)).len()>0{major(l,outline(title:none,target:figure.where(kind:k,outlined:true)))}
    }
    set page(numbering:"1",footer:context if counter(page).get().first()>1{align(center,counter(page).display("1"))},footer-descent:50%)
    counter(page).update(1)
    show heading:set text(weight:"bold")
    show heading.where(level:1):it=>{
      if it.numbering!=none{pagebreak(weak:true)}
      block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
        if it.numbering!=none{[CHAPTER #counter(heading).display("1")];linebreak()}
        upper(it.body)
      }))
    }
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    show heading.where(level:4):set text(weight:"bold")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular",style:"italic")
    if has("body"){s("body")}
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,[APPENDICES])
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,[APPENDIX #counter(heading).display("A"): #upper(appendix-name(it.body))]))
      set par(leading:single,spacing:single)
      s("appendix")
    }
    if has("irb_approval"){pagebreak(weak:true);heading(numbering:none,[IRB APPROVAL]);s("irb_approval")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,upper(val("reference_title",d:"REFERENCES")))
      render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if has("vita") and not meta.is_blind{
      pagebreak(weak:true)
      heading(numbering:none,[VITA])
      s("vita")
    }
  }
}
