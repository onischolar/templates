#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=get("document_kind",d:"thesis")
  let type-name=if kind=="dissertation"{"Dissertation"}else{"Thesis"}
  let numbered=get("heading_scheme",d:"apa")=="numbered"
  let number-seq=(..ns)=>ns.pos().filter(n=>n>0).map(str).join(".")
  let dept=get("department")
  let lead=15.6pt
  let single=2.6pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("abbreviations"))
    or has(at("acronyms"))
    or has(at("symbols"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements")) or has(at("epigraph"))))
  )
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=calc.max(1,app-nodes.filter(is-top).len())
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:(left:1.25in,right:1in,top:1.25in,bottom:1.25in),header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  {
    set align(center)
    {set par(leading:single,spacing:single);upper(meta.title)}
    v(1fr)
    [A #type-name]
    linebreak()
    [Presented to]
    if has(dept){linebreak();[The Faculty of the #dept]}
    linebreak()
    [San José State University]
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(name) or has(get("graduation")){
      v(1fr)
      if has(name){[by];linebreak();name}
      if has(get("graduation")){linebreak();get("graduation")}
    }
    v(26pt)
  }
  if full{
    pagebreak(weak:true)
    align(center+bottom,[
      #sym.copyright #get("copyright_year")
      #linebreak()
      #name
      #linebreak()
      ALL RIGHTS RESERVED
      #v(26pt)
    ])
    pagebreak(weak:true)
    {
      set align(center)
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [The Designated #type-name Committee Approves the #type-name Titled]
      v(2*14.6pt)
      upper(meta.title)
      v(2*14.6pt)
      if has(name){[by];v(14.6pt);name}
      if has(dept){v(2*14.6pt);[APPROVED FOR THE #upper(dept)]}
      v(2*14.6pt)
      [SAN JOSÉ STATE UNIVERSITY]
      if has(get("graduation")){v(2*14.6pt);get("graduation")}
      if not meta.is_blind and has(get("committee")){
        v(5*14.6pt)
        let members=get("committee").split("\n").filter(x=>x!="")
        let cells=()
        for member in members{
          let parts=member.split("|")
          cells.push(parts.first())
          cells.push(parts.slice(1).join("|"))
        }
        block(width:5in,grid(columns:(2.2in,1fr),column-gutter:.25in,row-gutter:14.6pt,align:left+top,..cells))
      }
    }
    if has(at("abstract")){
      pagebreak(weak:true)
      {
        set align(center)
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        [ABSTRACT]
        v(lead)
        upper(meta.title)
        if has(name){v(lead);[by #name]}
      }
      set par(first-line-indent:(amount:.25in,all:true),leading:lead,spacing:lead)
      at("abstract")
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:30pt)
    counter(page).update(5)
    set par(first-line-indent:(amount:.25in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:single)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    for (k,n) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS]),("epigraph",[EPIGRAPH])){
      if not meta.is_blind and has(at(k)){major(n,at(k),outlined:false)}
    }
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead+3pt}else{single},below:if e.level==1{single}else{0pt},sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{if app-count>1{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}else{[Appendix: ]}}
        else if e.element.numbering==none{[]}
        else if numbered{e.prefix()}
        else{[Chapter #counter(heading).at(e.element.location()).first(): ]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0 {
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    for (k,n) in (("abbreviations",[LIST OF ABBREVIATIONS]),("acronyms",[LIST OF ACRONYMS]),("symbols",[LIST OF SYMBOLS])){
      if has(at(k)){major(n,{set par(first-line-indent:0pt,leading:single,spacing:lead);at(k)})}
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.25in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if numbered{number-seq}else{"1."})
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:if numbered{number-seq}else{none})
    show heading.where(level:3):set heading(numbering:if numbered{number-seq}else{none})
    show heading.where(level:4):set heading(numbering:if numbered{number-seq}else{none})
    show heading.where(level:5):set heading(numbering:if numbered{number-seq}else{none})
    show heading.where(level:6):set heading(numbering:if numbered{number-seq}else{none})
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:single)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:single)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:single)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,
      align(if numbered{left}else{center},strong[
        #if numbered{context counter(heading).display("1");[ ]}else{[Chapter #context counter(heading).display("1"): ]}
        #it.body
      ])
    )
    show heading.where(level:2):it=>block(width:100%,above:lead+3pt,below:lead,sticky:true,align(left,
      if numbered{emph[#context counter(heading).display(number-seq) #it.body]}else{strong(it.body)}
    ))
    show heading.where(level:3):it=>block(width:100%,above:lead+3pt,below:lead,sticky:true,align(left,
      if numbered{[#context counter(heading).display(number-seq) #it.body]}else{strong(emph(it.body))}
    ))
    show heading.where(level:4):it=>strong[#if numbered{context counter(heading).display(number-seq);[ ]}#it.body. ]
    show heading.where(level:5):it=>strong(emph[#if numbered{context counter(heading).display(number-seq);[ ]}#it.body. ])
    show heading.where(level:6):it=>strong(emph[#if numbered{context counter(heading).display(number-seq);[ ]}#it.body. ])
    show quote.where(block:true):set block(inset:(left:.25in,right:0pt))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table.cell:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(4,5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.25in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A."}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix#if app-count>1{[ #context counter(heading).display("A")]}
        #linebreak()
        #it.body
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
