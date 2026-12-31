#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=if get("document_kind",d:"thesis")=="project"{"project"}else{"thesis"}
  let font=latin-serif
  let sz=12pt
  let lead=15.6pt
  let single=1.8pt
  let margins=(left:if get("binding",d:"electronic")=="bound"{1.5in}else{1in},right:1in,top:1in,bottom:1in)
  let title=upper(meta.title)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let committee=if meta.is_blind{()}else{get("committee").split("\n").filter(x=>x!="").map(x=>x.split("|"))}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  align(center,{
    v(48pt)
    title
    v(1fr)
    if has(name){upper(name)}
    for d in get("prior_degrees").split("\n").filter(x=>x!=""){linebreak();d}
    v(1fr)
    [A #kind submitted]
    linebreak()
    [in partial fulfilment of the requirements for the degree of]
    v(20pt)
    if has(get("degree_name")){strong(upper(get("degree_name")))}
    if has(get("program")){v(20pt);[in];v(20pt);upper(get("program"))}
    v(1fr)
    if has(get("department")){get("department");linebreak()}
    [University of Lethbridge]
    linebreak()
    [LETHBRIDGE, ALBERTA, CANADA]
    v(1fr)
    if has(name) and has(get("defence_year")){[© #name, #get("defence_year")]}
    v(36pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")){
    pagebreak(weak:true)
    {
      v(48pt)
      align(center,{
        title
        v(1fr)
        if has(name){upper(name)}
        v(1fr)
      })
      if has(get("defence_date")){[Date of Defence: #get("defence_date")];v(36pt)}
      if committee.len()>0{
        grid(columns:(1fr,1fr,.45fr),column-gutter:8pt,row-gutter:5pt,align:left+top,
          ..committee.map(m=>(
            m.at(0,default:""),m.at(1,default:""),m.at(2,default:""),
            grid.cell(colspan:3,block(below:14pt,[
              #m.at(3,default:"")
              #if has(m.at(4,default:"")){linebreak();m.at(4)}
            ]))
          )).flatten()
        )
      }
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:6pt)
    counter(page).update(3)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    if has(at("abstract-en")){major([ABSTRACT],at("abstract-en"))}
    if has(at("abstract")){major([ABSTRACT],at("abstract"))}
    if has(at("contributions")){major([CONTRIBUTIONS OF AUTHORS],at("contributions"))}
    if has(at("ethics")){major([ETHICS STATEMENT],at("ethics"))}
    if has(at("ai-disclosure")){major([USE OF GENERATIVE AI],at("ai-disclosure"))}
    if has(at("preface")){major([PREFACE],at("preface"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:if e.level==1{single+4pt}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([LIST OF ABBREVIATIONS],at("symbols"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      Chapter #context counter(heading).display("1"): #it.body
    ]))
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){for node in seq(at("body")){if is-top(node){pagebreak(weak:true)};node}}
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{if is-top(node){pagebreak(weak:true)};node}
    }
  }
}
