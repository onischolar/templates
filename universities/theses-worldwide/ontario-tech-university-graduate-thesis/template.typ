#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("degree_type",d:"masters")=="doctoral"
  let sz=12pt
  let lead=if get("line_spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  let single=1.8pt
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=calc.max(1,app.filter(is-top).len())
  let foot(fmt)=context align(center,counter(page).display(fmt))
  let refs()=block({
    set par(first-line-indent:0pt,leading:single,spacing:lead)
    render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
  })
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none)
  set text(font:latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  align(center,{
    strong(meta.title)
    v(1fr)
    [by]
    if has(name){v(lead);name}
    v(1fr)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [A thesis submitted to the School of Graduate and Postdoctoral Studies in partial fulfillment of the requirements for the degree of]
    }
    if has(get("degree_program")){v(lead);strong(get("degree_program"))}
    v(1fr)
    if has(get("department")){get("department");linebreak()}
    [University of Ontario Institute of Technology (Ontario Tech University)]
    linebreak()
    [Oshawa, Ontario, Canada]
    if has(get("approval_month")){linebreak();get("approval_month")}
    v(1fr)
    if has(name) and has(get("approval_month")){[© #name, #get("approval_month").split(" ").last()]}
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",footer:foot("i"),footer-descent:12pt)
    counter(page).update(2)
    let major(n,c,outlined:true,centered:false)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,if centered{align(center,it.body)}else{align(left,it.body)})
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    major([THESIS EXAMINATION INFORMATION],{
      align(center,{
        if has(name){[Submitted by: #name]}
        v(lead)
        [Thesis title: #meta.title]
        if has(get("degree_program")){linebreak();get("degree_program")}
      })
      if has(get("defence_date")){
        v(lead)
        [An oral defense of this thesis took place on #get("defence_date") in front of the following examining committee:]
      }
      if not meta.is_blind{
        let roles=(
          ("chair","Chair of Examining Committee"),
          ("supervisor","Research Supervisor"),
          ("co_supervisor","Research Co-supervisor"),
          ("member_one","Examining Committee Member"),
          ("member_two","Examining Committee Member"),
          (if doc{"university_examiner"}else{"thesis_examiner"},if doc{"University Examiner"}else{"Thesis Examiner"}),
          (if doc{"external_examiner"}else{"none"},if doc{"External Examiner"}else{""}),
        )
        if roles.any(r=>has(get(r.first()))){
          parbreak()
          strong[Examining Committee:]
          v(lead)
          grid(columns:(.46fr,.54fr),column-gutter:8pt,row-gutter:lead,align:left+top,
            ..roles.filter(r=>has(get(r.first()))).map(r=>(strong(r.last()),get(r.first()))).flatten()
          )
        }
      }
      if get("approved",d:"no")=="yes" and has(get("defence_date")) {
        v(lead)
        [The above committee determined that the thesis is acceptable in form and content and that a satisfactory knowledge of the field covered by the thesis was demonstrated by the candidate during an oral examination. A signed copy of the Certificate of Approval is available from the School of Graduate and Postdoctoral Studies.]
      }
    },centered:true)
    if has(at("abstract")){
      major([ABSTRACT],{
        at("abstract")
        if meta.keywords_list.len()>0 {parbreak();strong[Keywords: ];meta.keywords_list.join("; ")}
      })
    }
    if has(at("declaration")){major([AUTHOR’S DECLARATION],at("declaration"))}
    if has(at("contributions")){major([STATEMENT OF CONTRIBUTIONS],at("contributions"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead,justify:false)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first() ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    })
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead,justify:false)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([LIST OF ABBREVIATIONS AND SYMBOLS],at("symbols"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,[
      Chapter #context counter(heading).display("1") #it.body
    ])
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")) and get("references_position",d:"before")=="before"{major([References],refs())}
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      {
        set figure(outlined:false)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,[
          Appendix #context counter(heading).display("A"): #it.body
        ])
        if not app.any(is-top){heading(level:1,[Supplementary Material])}
        for node in app{if is-top(node){pagebreak(weak:true)};node}
      }
    }
    if has(at("bibliography")) and get("references_position",d:"before")=="after"{major([References],refs())}
    if has(at("glossary")){major([Glossary],at("glossary"))}
  }
}
