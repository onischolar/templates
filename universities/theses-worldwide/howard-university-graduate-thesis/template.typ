#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let phd=get("degree",d:"thesis")=="dissertation"
  let doc-kind=if phd{"Dissertation"}else{"Thesis"}
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let visible=not meta.is_blind
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("abbreviations"))
    or has(at("symbols"))
    or has(at("bib_manual"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let font=if get("font_family",d:"serif")=="helvetica"{("Helvetica",)+latin-sans}else{latin-serif}
  let decimal=get("heading_scheme",d:"decimal")=="decimal"
  let bychapter=get("figure_numbering",d:"continuous")=="chapter"
  let single=1.8pt
  let double=15.6pt
  let degree=get("degree_name",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
  let dept=get("department")
  let refs-title=if get("references_title",d:"REFERENCES")=="BIBLIOGRAPHY"{[BIBLIOGRAPHY]}else{[REFERENCES]}
  let rows=if has(get("committee_members")){str(get("committee_members")).split("\n").filter(s=>s!="")}else{()}
  let folio(n)=context{align(center,counter(page).display(n))}
  set document(title:if has(meta.title){meta.title}else{doc-kind},author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:font,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  {
    set align(center)
    [HOWARD UNIVERSITY]
    v(27.6pt)
    strong(meta.title)
    v(1fr)
    [A #doc-kind #linebreak() Submitted to the Faculty of the #linebreak() Graduate School]
    v(.55fr)
    [of]
    v(.55fr)
    strong[HOWARD UNIVERSITY]
    v(.55fr)
    [in partial fulfillment of #linebreak() the requirements for the #linebreak() degree of]
    v(.65fr)
    strong(if phd{upper(degree)}else{degree})
    v(.65fr)
    if has(dept){[Department of #dept]}
    v(.65fr)
    if has(name){[by];v(.65fr);strong(name);v(.5fr)}
    [Washington, D.C.]
    if has(get("graduation")){linebreak();get("graduation")}
    v(18pt)
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    set heading(numbering:none,outlined:true)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:29.4pt,sticky:true)
    set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true))
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      v(30pt)
      align(center,[
        #strong[HOWARD UNIVERSITY] #linebreak()
        #strong[GRADUATE SCHOOL] #linebreak()
        #strong[DEPARTMENT OF #upper(dept)]
      ])
      v(13.8pt)
      heading(upper(doc-kind)+[ COMMITTEE])
      let signature(c,role:none)=block(above:0pt,below:0pt,breakable:false,{
        line(length:100%,stroke:.5pt)
        v(2pt)
        c
        if has(role){linebreak();role}
      })
      align(right,block(width:54%,{
        set align(left)
        v(24pt)
        signature(if visible{get("committee_chair")}else{""},role:[Chairperson])
        for i in range(calc.max(3,rows.len())){
          v(if i==0{39.4pt}else{53.2pt})
          signature(if visible and i < rows.len(){rows.at(i)}else{""})
        }
        v(53.2pt)
        signature(if visible{get("external_examiner")}else{""},role:if visible{get("external_institution")}else{""})
      }))
      v(65pt)
      align(left,block(width:48%,signature(if visible{get("advisor")}else{""},role:[#doc-kind Advisor])))
      v(16pt)
      [Candidate: #if visible{name}]
      v(13.8pt)
      [Date of Defense: #if visible{get("defense")}]
    }
    pagebreak(weak:true)
    if visible and has(get("copyright_year")){
      align(center+horizon,[© #get("copyright_year") #name #linebreak() All rights reserved.])
      pagebreak(weak:true)
    }
    let front(n,c,outlined:true)={
      heading(outlined:outlined,n)
      c
      pagebreak(weak:true)
    }
    if visible and has(at("dedication")){front([DEDICATION],at("dedication"))}
    if visible and has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if has(at("abstract")){front([ABSTRACT],at("abstract"))}
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry: e=>{
        let h=e.element
        let appendix=h.supplement==[Appendix]
        let prefix=if h.numbering!=none{if appendix{[Appendix #e.prefix()]}else{e.prefix()}}else{none}
        let body=if e.level==1 and h.numbering!=none{upper(e.body())}else{e.body()}
        block(above:if e.level <= 2{13.8pt}else{0pt},below:if e.level <= 2{13.8pt}else{0pt},link(h.location(),pad(left:if appendix{36pt}else{0pt},e.indented(prefix,[#body #box(width:1fr,repeat([.],gap:.08em)) #e.page()]))))
      }
      front([TABLE OF CONTENTS],outline(title:none,depth:4,indent:36pt),outlined:false)
    }
    context{
      if query(figure.where(kind:table)).len()>0{
        front([LIST OF TABLES],{
          set par(leading:single,spacing:single,first-line-indent:0pt)
          show outline.entry:set block(above:13.8pt,below:13.8pt)
          outline(title:none,target:figure.where(kind:table))
        })
      }
      if query(figure.where(kind:image)).len()>0{
        front([LIST OF FIGURES],{
          set par(leading:single,spacing:single,first-line-indent:0pt)
          show outline.entry:set block(above:13.8pt,below:13.8pt)
          outline(title:none,target:figure.where(kind:image))
        })
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    if has(at("symbols")){front([LIST OF SYMBOLS],at("symbols"))}
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{folio("1")}else{none},footer-descent:24pt)
  show:oni-academic-defaults.with(continued:(page,last)=>pad(bottom:4pt,[continued]),repeat-caption:false)
  set text(font:font,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:"1.",supplement:[Chapter],outlined:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:double+8pt,below:double,sticky:true)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1): h=>{
    pagebreak(weak:true)
    if (bychapter or h.supplement==[Appendix]) and h.numbering!=none{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      if h.supplement==[Appendix]{counter(math.equation).update(0)}
    }
    block(width:100%,above:0pt,below:double,sticky:true,align(center,{
      if h.numbering!=none{
        if h.supplement==[Appendix]{[APPENDIX #context counter(heading).display("A") #h.body]}
        else{[CHAPTER #context counter(heading).display(h.numbering) #upper(h.body)]}
      }else{upper(h.body)}
    }))
  }
  show heading.where(level:2):set heading(numbering:if decimal{"1.1"}else{none},supplement:[Section])
  show heading.where(level:3):set heading(numbering:if decimal{"1.1.1"}else{none},supplement:[Section])
  show heading.where(level:4):set heading(numbering:if decimal{"1.1.1.1"}else{none},supplement:[Section])
  show heading.where(level:5):set heading(numbering:if decimal{"1.1.1.1.1"}else{none},supplement:[Section])
  show heading.where(level:2):set align(if decimal{left}else{center})
  show heading.where(level:3): hd=>{if decimal{context counter(heading).display(hd.numbering);h(.5em)};underline(hd.body)}
  show heading.where(level:4): h=>align(left,if decimal{h}else{pad(left:.5in,underline(h.body))})
  show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
  show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
  set figure(numbering:if bychapter{n=>[#counter(heading).get().first().#n]}else{"1"},gap:12pt)
  show figure:set block(above:30pt,below:30pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption: c=>block(width:100%,{
    if c.kind==table{
      set align(left)
      strong([#c.supplement #c.counter.display(c.numbering)])
      v(13.8pt)
      underline(c.body)
    }else{
      align(center,[#c.supplement #c.counter.display(c.numbering). #c.body])
    }
  })
  show table:set par(leading:single,spacing:single,first-line-indent:0pt)
  set table(inset:(x:5pt,top:4pt,bottom:7pt),align:left+top)
  counter(heading).update(0)
  at("body")
  if has(at("appendix")){
    pagebreak(weak:true)
    context{
      let count=query(heading.where(level:1,supplement:[Appendix])).len()
      if count>1{heading(numbering:none,[APPENDICES])}
    }
    pagebreak(weak:true)
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    at("appendix")
  }
  if has(at("bibliography")){
    heading(numbering:none,refs-title)
    set par(leading:single,spacing:double,first-line-indent:0pt)
    if slots.bib_entries.len()>0{
      if has(at("bib_manual")){at("bib_manual");v(15.6pt)}
      for e in slots.bib_entries{
        let item=oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:.5in,leading:single,entry-spacing:13.8pt)
        context block(above:0pt,below:15.6pt,breakable:oni-exceeds-page(item),item)
      }
    }else{render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:13.8pt)}
  }
}
