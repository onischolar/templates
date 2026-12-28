#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let get(k, d: "") = meta.at(k, default:d)
  let at(k) = slots.at(k, default:none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind = get("document_kind",d:"thesis")
  let type-name = if kind=="dissertation" {[A DISSERTATION]} else if kind=="project" {[A PROJECT REPORT]} else {[A THESIS]}
  let hierarchical = get("heading_scheme",d:"unnumbered")=="hierarchical"
  let lead = 15.6pt
  let single = 1.8pt
  let full = (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("abbreviations"))
    or has(at("symbols"))
    or has(at("works"))
    or has(at("preface"))
    or (not meta.is_blind and (has(at("acknowledgements"))))
  )
  let folio(fmt) = context align(center, counter(page).display(fmt))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and { let l=c.fields().at("level",default:auto); if l==auto{c.fields().at("depth",default:1)==1}else{l==1} }
  let app-nodes = if has(at("appendix")) {seq(at("appendix"))}else{()}
  let app-count = calc.max(1, app-nodes.filter(is-top).len())
  let ref-title = if get("bibliography_heading")=="bibliography" {[BIBLIOGRAPHY]}else if get("bibliography_heading")=="works-cited"{[WORKS CITED]}else{[REFERENCES]}
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",) + latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  // Title groups fill the page; long titles wrap from a long first line to shorter lines.
  {
    set align(center)
    context {
      let lines=()
      let current=""
      let limit=6.5in
      for word in upper(meta.title).split(" ").filter(x=>x!="") {
        let trial=if current==""{word}else{current+" "+word}
        if current!="" and measure(strong(trial)).width>limit {
          lines.push(current)
          limit=calc.max(100pt,measure(strong(current)).width)
          current=word
        }else{current=trial}
      }
      if current!=""{lines.push(current)}
      strong(lines.join(linebreak()))
    }
    v(1fr)
    type-name
    linebreak()
    if has(get("department")) {[Presented to the #get("department")]; linebreak()}
    [California State University, Long Beach]
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if not meta.is_blind and (has(get("committee")) or has(get("designee"))) {
      v(1fr)
      {
        set par(leading:single,spacing:single)
        if has(get("committee")) {
          [Committee Members:]
          for member in get("committee").split("\n").filter(x=>x!="") {linebreak();member}
        }
        if has(get("designee")) {
          parbreak()
          v(6pt)
          [College Designee:]
          linebreak()
          get("designee")
        }
      }
    }
    if has(name) or has(get("graduation")) {
      v(1fr)
      if has(name){[By #name]}
      if not meta.is_blind and has(get("previous_degree")){linebreak();get("previous_degree")}
      if has(get("graduation")) {linebreak();get("graduation")}
    }
  }
  if not meta.is_blind and has(get("copyright_year")) and has(name) {
    pagebreak(weak:true)
    v(20*27.6pt)
    align(center,[Copyright #get("copyright_year")#linebreak()#name#linebreak()ALL RIGHTS RESERVED])
  }
  if full {
    pagebreak(weak:true)
    set page(numbering:"i",margin:(top:1in,bottom:78pt,left:1in,right:1in),footer:folio("i"),footer-descent:6pt)
    counter(page).update(2)
    set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true))
    let major(n,c,outlined:true) = {
      pagebreak(weak:true)
      {
        show heading: set text(size:12pt,weight:"bold")
        show heading: set par(first-line-indent:0pt,leading:lead)
        show heading: set block(width:100%,above:0pt,below:lead,sticky:true)
        show heading: set align(center)
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(at("abstract")){
      major([ABSTRACT],{
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();[#emph[Keywords:] #meta.keywords_list.join(", ")]}
      })
    }
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"))}
    context if query(heading.where(outlined:true)).len()>0 { major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry: it=>block(above:lead,below:lead,
        link(it.element.location(),it.indented(if it.element.numbering==none{if it.element.supplement==[Appendix] and it.body()!=[APPENDIX]{[APPENDIX: ]}else{[]}}else{it.prefix()},[
          #upper(it.body()) #box(width:1fr,repeat([.],gap:.07em)) #it.page()
        ]))
      )
      outline(title:none,depth:1,indent:18pt)
    },outlined:false) }
    for (k,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(label,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry: it=>block(above:lead,below:lead,
              link(it.element.location(),it.indented([#it.element.counter.at(it.element.location()).first().],[
                #it.body() #box(width:1fr,repeat([.],gap:.07em)) #it.page()
              ]))
            )
            outline(title:none,target:target,indent:18pt)
          })
        }
      }
    }
    for (k,label) in (("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF NOMENCLATURE]),("works",[LIST OF WORKS]),("preface",[PREFACE])){
      if has(at(k)){major(label,at(k))}
    }
    pagebreak(weak:true)
    set page(numbering:"1",margin:(top:1in,bottom:78pt,left:1in,right:1in),footer:folio("1"),footer-descent:6pt)
    counter(page).update(1)
    show: oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context layout(size => {
        let offset = calc.min(0pt,(size.width - 6.5in)/2)
        pad(bottom:4pt,align(left,move(dx:offset,text(size:12pt,weight:"bold")[TABLE #counter(figure.where(kind:table)).display("1"). Continued])))
      })
    })
    set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
    let tables=figure.where(kind:table)
    let images=figure.where(kind:image)
    let equations=math.equation
    set heading(numbering:if hierarchical{"1.1"}else{"1."})
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:if hierarchical{"1.1"}else{none})
    show heading.where(level:3):set heading(numbering:if hierarchical{"1.1"}else{none})
    show heading.where(level:4):set heading(numbering:if hierarchical{"1.1"}else{none})
    show heading.where(level:5):set heading(numbering:if hierarchical{"1.1"}else{none})
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("1")
      #linebreak()
      #upper(it.body)
    ]))
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set align(left)
    show heading.where(level:4):it=>strong[#if hierarchical{context counter(heading).display("1.1");[ ]}#it.body. ]
    show heading.where(level:6):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:6):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:5):it=>strong(emph[#if hierarchical{context counter(heading).display("1.1");[ ]}#it.body. ])
    set figure(numbering:"1",gap:6pt)
    set math.equation(numbering:"(1)")
    set figure.caption(separator:[. ])
    show figure:set block(above:18pt,below:18pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{4pt}else{0pt},align(left,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      strong[#upper(c.supplement) #context c.counter.display(c.numbering). #c.body#if c.kind==image and not c.body.fields().at("text",default:"").ends-with("."){[.]}]
    }))
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table.cell:set text(size:11pt)
    set footnote.entry(separator:line(length:2in,stroke:.5pt))
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:(amount:.5in,all:true),leading:single,spacing:14pt)
    show quote.where(block:true):set block(inset:(left:.5in))
    show link:set text(fill:black)
    counter(heading).update(0)
    if has(at("body")){
      let source=oni-run-in-headings(at("body"))
      for node in seq(source){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      if app-count>1{
        { show heading: it=>strong(it.body); align(center+horizon,heading(level:1,numbering:none,[APPENDICES])) }
        pagebreak(weak:true)
      }
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A."}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>align(center+horizon,block(width:100%,align(center,[
        APPENDIX#if app-count>1{[ #context counter(heading).display("A")]}#if it.body != [APPENDIX]{linebreak();upper(it.body)}
      ])))
      if app-count==1 and not app-nodes.any(is-top){
        heading(level:1,numbering:none,[APPENDIX])
        pagebreak(weak:true)
      }
      for node in app-nodes {
        if is-top(node){pagebreak(weak:true)}
        node
        if is-top(node){pagebreak(weak:true)}
      }
    }
    if has(at("bibliography")){
      pagebreak(weak:true)
      {
        show heading: set align(center+horizon)
        show heading: it=>block(width:100%, align(center+horizon, strong(it.body)))
        heading(level:1,numbering:none,ref-title)
      }
      pagebreak(weak:true)
      {
        set align(center)
        strong(ref-title)
      }
      set par(first-line-indent:0pt,leading:single,spacing:14pt)
      render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:14pt)
    }
  }
}
