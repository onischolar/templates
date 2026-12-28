#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join(", ")
  let school=[The Hong Kong University of Science and Technology]
  let degree=if g("degree")=="mphil"{[Master of Philosophy]}else{[Doctor of Philosophy]}
  let margin=if g("margin")=="30"{30mm}else{25mm}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:(..latin-serif,..zh-serif),size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:"1.1")
  set page(paper:"a4",margin:margin,numbering:"i",number-align:center+bottom)
  show quote.where(block:true):set par(leading:0pt,spacing:0pt)
  show footnote.entry:set par(leading:0pt,spacing:0pt)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:8.7pt,spacing:8.7pt,justify:false)
  let start(t,b,listed:true)={pb();align(center,heading(t,numbering:none,outlined:listed));b}
  align(center,{
    v(.35fr);block(meta.title)
    if who not in (none, ""){v(.65fr);[by];v(18pt);block(who)}
    v(1fr)
    [A Thesis Submitted in Partial Fulfillment of the Requirements for the Degree of #degree]
    if g("programme")!=""{parbreak();[in #g("programme")]}
    v(14pt);school
    if g("submission_month")!=""{v(.7fr);g("submission_month")}
    v(.7fr)
  })
  let abstract=s("abstract")
  if abstract!=none{
    start([Abstract],{
      align(center,{
        block(meta.title)
        if who not in (none, ""){block([by #who])}
        if g("department")!=""{block(g("department"))}
        block(school)
      })
      v(14pt)
      set par(leading:0pt,spacing:0pt)
      abstract
    })
  }
  let line-for(t)=block(above:14pt,below:5pt,{
    line(length:83mm,stroke:.5pt)
    if t!=""{parbreak();t}
  })
  if not blind{
    start([Authorization],if has("authorization"){s("authorization")}else{
      [I authorize The Hong Kong University of Science and Technology to lend or reproduce this thesis, in whole or in part, for scholarly research. The University Library may make the thesis available for scholarly research on a non-exclusive basis.]
      v(27pt);line-for(who)
      if g("authorization_date")!=""{g("authorization_date")}
    })
    start([Signature Page],if has("signature"){s("signature")}else{
      align(center,{
        block(meta.title)
        if who not in (none, ""){block([by #who])}
        v(20pt)
        let supers=if g("supervisors")==""{("Thesis Supervisor",)}else{g("supervisors").split("\n").filter(n=>n!="")}
        for n in supers{line-for(n)}
        line-for(if g("department_head")==""{"Department Head"}else{g("department_head")})
        if g("department")!=""{parbreak();g("department")}
        if g("signature_date")!=""{v(12pt);g("signature_date")}
      })
    })
    if has("acknowledgements"){start([Acknowledgments],s("acknowledgements"))}
  }
  context if query(heading.where(depth:1)).any(x=>x.numbering!=none){
    start([Table of Contents],outline(title:none,depth:4),listed:false)
  }
  context if g("list_figures")==true and query(figure.where(kind:image)).any(f=>f.outlined){
    start([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false)
  }
  context if g("list_tables")==true and query(figure.where(kind:table)).any(f=>f.outlined){
    start([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false)
  }
  pb()
  set page(numbering:"1")
  counter(page).update(1)
  {
    show heading.where(level:1): it=>context{
      pb()
      let no=counter(heading).at(it.location())
      align(center,block(below:16pt,sticky:true,[
        #(if g("major_section_pages")==true{[Section]}else{[Chapter]}) #numbering("1",no.first()) \
        #it.body
      ]))
    }
    set par(spacing:15pt)
    s("body")
  }
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    start([Bibliography and References],render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt))
  }
  if has("appendix"){start([Appendix],{set heading(numbering:"A.1", supplement: [Appendix]);counter(heading).update(0);s("appendix")})}
}
