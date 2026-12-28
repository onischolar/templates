#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=get("document_kind",d:"thesis")
  let type-name=if kind=="dissertation"{"Dissertation"}else if kind=="project"{"Project Report"}else{"Thesis"}
  let dept=if kind=="dissertation"{"Charter College of Education"}else{get("department")}
  let degree=if kind=="dissertation"{"Doctor of Education"}else{get("degree_name")}
  let discipline=if kind=="dissertation"{"Educational Leadership"}else{get("discipline")}
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("abbreviations"))
    or has(at("figures"))
    or has(at("endnotes"))
    or has(at("glossary"))
    or has(at("index"))
    or (not meta.is_blind and (has(at("acknowledgements")) or has(at("dedication"))))
  )
  let lead=15.6pt
  let single=1.8pt
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=calc.max(1,app-nodes.filter(is-top).len())
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:(top:1in,bottom:1in,left:1.25in,right:1.25in),header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  {
    set align(center)
    context {
      let lines=()
      let current=""
      let limit=6in
      for word in upper(meta.title).split(" ").filter(x=>x!=""){
        let trial=if current==""{word}else{current+" "+word}
        if current!="" and measure(trial).width>limit{
          lines.push(current)
          limit=calc.max(100pt,measure(current).width)
          current=word
        }else{current=trial}
      }
      if current!=""{lines.push(current)}
      lines.join(linebreak())
    }
    v(1fr)
    [A #type-name]
    linebreak()
    [Presented to]
    if has(dept){linebreak();[The Faculty of the #dept]}
    linebreak()
    [California State University, Los Angeles]
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(degree){linebreak();degree}
    if has(discipline){linebreak();[in];linebreak();discipline}
    if has(name) or has(get("graduation")){
      v(1fr)
      if has(name){[By];linebreak();name}
      if has(get("graduation")){linebreak();get("graduation")}
    }
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",margin:(top:1in,bottom:78pt,left:1.25in,right:1.25in),footer:folio("i"),footer-descent:21pt)
    counter(page).update(2)
    align(center+bottom,[
      #sym.copyright #get("copyright_year")
      #linebreak()
      #name
      #linebreak()
      ALL RIGHTS RESERVED
    ])
    pagebreak(weak:true)
    align(center,[
      The #lower(type-name)#if has(name){[ of #name]} is approved.
      #if not meta.is_blind{
        for member in get("committee").split("\n").filter(x=>x!=""){linebreak();member}
        if has(get("department_chair")){linebreak();get("department_chair")}
      }
      #v(48pt)
      California State University, Los Angeles
      #if has(get("graduation")){linebreak();get("graduation")}
    ])
    pagebreak(weak:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(at("abstract")){
      major([ABSTRACT],{
        {
          set align(center)
          set par(first-line-indent:0pt,leading:lead)
          meta.title
          if has(name){linebreak();[By];linebreak();name}
        }
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
      })
    }
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:e=>context {
        let chs=query(heading.where(level:1,outlined:true,supplement:[Chapter])).filter(x=>x.numbering!=none)
        let aps=query(heading.where(level:1,outlined:true,supplement:[Appendix]))
        let group=if chs.len()>0 and e.element.location()==chs.first().location(){[Chapter]}else if app-count>1 and aps.len()>0 and e.element.location()==aps.first().location(){[Appendices]}else{none}
        block(above:if e.level==1{lead+2pt}else{lead},below:0pt,sticky:e.level==1,link(e.element.location(),{
          if group!=none{block(above:lead+2pt,below:lead,sticky:true,group)}
          e.indented(
            if e.element.supplement==[Appendix]{if app-count>1{[#numbering("A",counter(heading).at(e.element.location()).first()). ]}else{[Appendix: ]}}else if e.element.numbering==none{[]}else{[#counter(heading).at(e.element.location()).first(). ]},
            [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
          )
        }))
      }
      outline(title:none,depth:3,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:lead,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("abbreviations")){major([LIST OF TERMS],at("abbreviations"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:4):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("1")
      #linebreak()
      #it.body
    ]))
    show heading.where(level:2):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(center,strong(it.body)))
    show heading.where(level:3):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(left,strong(it.body)))
    show heading.where(level:4):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(left,strong(emph(it.body))))
    show heading.where(level:5):it=>strong[#it.body. ]
    show heading.where(level:6):it=>strong(emph[#it.body. ])
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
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
    show table.cell:set text(size:11pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("figures")){major([FIGURES AND TABLES],at("figures"))}
    if has(at("endnotes")){major([ENDNOTES],at("endnotes"))}
    if has(at("glossary")){major([GLOSSARY],at("glossary"))}
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A."}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        APPENDIX#if app-count>1{[ #context counter(heading).display("A")]}
        #linebreak()
        #it.body
      ]))
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(left,[Table #if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}#counter(figure.where(kind:table)).display("1") (continued)]))
      })
      set figure(numbering:n=>[#if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}#n])
      set math.equation(numbering:n=>[(#if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}.#n)])
      if not app-nodes.any(is-top){
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        heading(level:1,[Supplementary Material])
      }
      for node in app-nodes{
        if is-top(node){
          pagebreak(weak:true)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        node
      }
    }
    if has(at("index")){major([INDEX],at("index"))}
  }
}
