#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let kind=get("degree",d:"thesis")
  let phd=kind=="dissertation"
  let doc-kind=if phd{"DISSERTATION"}else if kind=="creative"{"CREATIVE PROJECT"}else if kind=="research"{"RESEARCH PAPER"}else{"THESIS"}
  let output=get("output",d:"body")
  let visible=not meta.is_blind
  let name=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=get("degree_name")
  let size=if get("body_size",d:"12")=="10"{10pt}else if get("body_size",d:"12")=="11"{11pt}else{12pt}
  let single=.15*size
  let double=1.3*size
  let numeric=get("headings",d:"chapters")
  let pos=get("page_number_position",d:"top-right")
  let count=get("page_count",d:"auto")
  let count-cover=count=="include" or (count=="auto" and phd)
  let full=has(at("body")) or has(at("appendix")) or has(at("abstract")) or has(at("bibliography")) or has(at("acknowledgements")) or has(at("dedication"))
  let folio(where)=context{align(where,counter(page).display("1"))}
  set document(title:if has(meta.title){meta.title}else{doc-kind},author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:0pt,justify:false)
  let abstract-page()={
    heading(numbering:none,[ABSTRACT])
    [#strong[#doc-kind:] #meta.title]
    parbreak()
    if has(name){[#strong[STUDENT:] #name];parbreak()}
    if has(degree){[#strong[DEGREE:] #degree];parbreak()}
    if has(get("college")){[#strong[COLLEGE:] #get("college")];parbreak()}
    if has(get("graduation")){[#strong[DATE:] #get("graduation")];parbreak()}
    if has(get("paper_pages")){[#strong[PAGES:] #get("paper_pages")];parbreak()}
    v(single+size)
    {
      set par(first-line-indent:(amount:.5in,all:true),leading:double,spacing:double)
      at("abstract")
    }
  }
  if output=="abstract"{
    set heading(numbering:none,outlined:false)
    show heading:set align(center)
    show heading:set text(size:size,weight:"bold")
    show heading:set block(above:0pt,below:double,sticky:true)
    abstract-page()
  }else{
    {
      set align(center)
      v(27.6pt)
      upper(meta.title)
      v(1fr)
      [A #doc-kind]
      linebreak()
      [SUBMITTED TO THE GRADUATE SCHOOL]
      linebreak()
      [IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]
      linebreak()
      [FOR THE DEGREE]
      if has(degree){linebreak();upper(degree)}
      if has(name){linebreak();[BY];linebreak();upper(name)}
      if visible and has(get("advisor")){
        linebreak()
        [#if phd{[DISSERTATION ADVISOR:]}else{[ADVISOR –]} #upper(get("advisor"))]
      }
      v(1fr)
      [BALL STATE UNIVERSITY]
      linebreak()
      [MUNCIE, INDIANA]
      if has(get("graduation")){linebreak();upper(get("graduation"))}
      v(24pt)
    }
    if full{
      pagebreak(weak:true)
      if not count-cover{counter(page).update(1)}
    }
    set page(numbering:if full{"1"}else{none},
      header:if full and pos=="top-right"{folio(right)}else{none},
      footer:if full and pos!="top-right"{folio(if pos=="bottom-right"{right}else{center})}else{none},
      header-ascent:6pt,footer-descent:2pt)
    set heading(numbering:none,outlined:false)
    show heading:set text(size:size,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:double,sticky:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:double,spacing:double)
    let front(n,c,outlined:false)={
      pagebreak(weak:true)
      heading(outlined:outlined,n)
      c
    }
    if visible and has(at("dedication")){front([DEDICATION],at("dedication"))}
    if visible and has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    let omitted-section-notice={
    if output=="body" and has(at("abstract")){
      block(width:100%,above:8pt,below:8pt,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        [The abstract is not included in this PDF. Select Abstract in the export options to create the separate submission file.]
      })
    }
    }
    if output=="preview" and has(at("abstract")){
      pagebreak(weak:true)
      show heading:set heading(outlined:true)
      abstract-page()
    }
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:double,spacing:double)
          show outline.entry:set block(above:double,below:double)
          show outline.entry: e=>{
            if e.element.supplement==[Appendix] and e.level==1{
              link(e.element.location(),e.indented([Appendix #e.prefix():],[#e.body() #box(width:1fr,e.fill) #e.page()]))
            }else{e}
          }
          outline(title:none,depth:3,indent:24pt)
          omitted-section-notice
        })
      }else{omitted-section-notice}
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],{
          set par(first-line-indent:0pt,leading:double,spacing:double)
          show outline.entry:set block(above:double,below:double)
          outline(title:none,target:figure.where(kind:table))
        },outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],{
          set par(first-line-indent:0pt,leading:double,spacing:double)
          show outline.entry:set block(above:double,below:double)
          outline(title:none,target:figure.where(kind:image))
        },outlined:true)
      }
    }
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"),outlined:true)}
    show:oni-academic-defaults
    set text(font:latin-serif,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:(amount:.5in,all:true),leading:double,spacing:double)
    set heading(numbering:if numeric=="decimal"{"1.1"}else{none},supplement:[Section],outlined:true)
    show heading.where(level:1):set heading(numbering:if numeric=="chapters"{n=>[Chapter #n:]}else if numeric=="decimal"{"1."}else{none},supplement:[Chapter])
    show heading:set par(first-line-indent:0pt)
    show heading:set text(size:size,weight:"bold")
    show heading:set block(above:double+6pt,below:double,sticky:true)
    show heading.where(level:2):set align(left)
    show heading.where(level:3):set align(left)
    show heading.where(level:4):set align(left)
    show heading.where(level:5):set align(left)
    show heading.where(level:6):set align(left)
    show heading.where(level:1): h=>{
      pagebreak(weak:true)
      align(center,h)
    }
    show heading.where(level:2):set heading(numbering:if numeric=="decimal"{"1.1"}else{none},supplement:[Section])
    show heading.where(level:3):set heading(numbering:if numeric=="decimal"{"1.1.1"}else{none},supplement:[Section])
    show heading.where(level:4):set heading(numbering:if numeric=="decimal"{"1.1.1.1"}else{none},supplement:[Section])
    show heading.where(level:5):set heading(numbering:if numeric=="decimal"{"1.1.1.1.1"}else{none},supplement:[Section])
    show heading.where(level:6):set heading(numbering:if numeric=="decimal"{"1.1.1.1.1.1"}else{none},supplement:[Section])
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
    show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    set figure(numbering:"1",gap:8pt)
    show figure:set block(above:double,below:double)
    show figure.caption:set text(size:size)
    show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table:set text(size:10pt)
    show table:set par(leading:single,spacing:single,first-line-indent:0pt)
    set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
    if has(at("body")){
      pagebreak(weak:true)
      counter(heading).update(0)
      at("body")
    }
    if has(at("bibliography")){
      heading(numbering:none,[References])
      set par(leading:single,spacing:single+size,first-line-indent:0pt)
      render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:single+size)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:2):set heading(numbering:if numeric=="decimal"{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:3):set heading(numbering:if numeric=="decimal"{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:4):set heading(numbering:if numeric=="decimal"{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:5):set heading(numbering:if numeric=="decimal"{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:6):set heading(numbering:if numeric=="decimal"{"A.1"}else{none},supplement:[Appendix])
      set figure(numbering:n=>[#counter(heading).display("A").#n])
      set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        align(center,[
          Appendix #context counter(heading).display("A"): #h.body
        ])
      }
      show list:set par(leading:single,spacing:single,first-line-indent:0pt)
      show enum:set par(leading:single,spacing:single,first-line-indent:0pt)
      at("appendix")
    }
  }
}
