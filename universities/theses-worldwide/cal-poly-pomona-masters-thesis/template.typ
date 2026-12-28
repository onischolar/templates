#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=get("document_kind",d:"thesis")
  let type-name=if kind=="project"{"Project"}else{"Thesis"}
  let font-name=get("font_name")
  let font-set=if lower(font-name)=="arial"{
    ("Arial",)+latin-sans
  }else if lower(font-name)=="calibri"{
    ("Calibri",)+latin-sans
  }else{
    ("Times New Roman",)+latin-serif
  }
  let size-key=get("font_size",d:"12")
  let sz=if size-key=="10"{10pt}else if size-key=="11"{11pt}else{12pt}
  let lead=sz*1.3
  let single=sz*.15
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or (not meta.is_blind and (has(at("acknowledgements"))))
  )
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=calc.max(1,app-nodes.filter(is-top).len())
  let ref-title=if get("bibliography_heading")=="bibliography"{[BIBLIOGRAPHY]}else if get("bibliography_heading")=="works-cited"{[WORKS CITED]}else{[REFERENCES]}
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:font-set,size:sz,lang:"en",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  {
    set align(center)
    strong(upper(meta.title))
    v(2*(sz+lead))
    [A #type-name]
    linebreak()
    [Presented to the]
    linebreak()
    [Faculty of]
    linebreak()
    [California State Polytechnic University, Pomona]
    v(2*(sz+lead))
    [In Partial Fulfillment]
    linebreak()
    [Of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("program")){linebreak();[In];linebreak();get("program")}
    if has(name) or has(get("year")){
      v(sz+lead)
      if has(name){[By];linebreak();name}
      if has(get("year")){linebreak();get("year")}
    }
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:20pt)
    counter(page).update(2)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(center,strong(it.body)))
      show heading:set text(size:sz)
      heading(level:1,numbering:none,[COMMITTEE MEMBERSHIP])
      v(3*(sz+single))
      grid(columns:(2.0in,1fr),column-gutter:.2in,row-gutter:2*(sz+single),align:left+top,
        strong(upper(type-name)+":"),upper(meta.title),
        [*AUTHOR:*],name,
        [*DATE SUBMITTED:*],[
          #get("semester") #get("year")
          #if has(get("department")){linebreak();linebreak();[Department of #get("department")]}
        ]
      )
      if not meta.is_blind{
        v(4*(sz+single))
        align(center,{
          if has(get("committee_chair")){
            for line in get("committee_chair").split("\n").filter(x=>x!=""){line;linebreak()}
            [#type-name Committee Chair]
            if has(get("chair_title")){linebreak();get("chair_title")}
            v(2*(sz+single))
          }
          for member in get("committee").split("\n\n").filter(x=>x!=""){
            for line in member.split("\n").filter(x=>x!=""){line;linebreak()}
            v(2*(sz+single))
          }
        })
      }
    }
    pagebreak(weak:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong(it.body)))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if has(at("abstract")){major([ABSTRACT],at("abstract"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead+4pt}else{lead},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{if app-count>1{[APPENDIX #numbering("A",counter(heading).at(e.element.location()).first()): ]}else{[APPENDIX: ]}}else if e.element.numbering==none{[]}else{[CHAPTER #counter(heading).at(e.element.location()).first(): ]},
        [#if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.35in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:lead,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,emph[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
      CHAPTER #context counter(heading).display("1"):
      #linebreak()
      #upper(it.body)
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(style:"italic",weight:"bold")
    show heading.where(level:4):set text(weight:"bold")
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(size:sz)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(center)
    show figure.caption:set text(style:"italic")
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show table.cell:set text(size:sz)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major(ref-title,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A."}else{none}, supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
        APPENDIX#if app-count>1{[ #context counter(heading).display("A")]}
        #linebreak()
        #upper(it.body)
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
