#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","declaration","preface","glossary").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let phd = get("document_kind") == "dissertation"
  let kind = if phd { [A DISSERTATION] } else { [A THESIS] }
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, first-line-indent: (amount: .5in, all: true))
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width:100%, above:24pt, below:12pt, sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(weight:"bold",style:"italic")
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(style:"italic")
  let front(t,b,listed:true,top:0pt)={
    pagebreak(weak:true)
    if top>0pt { v(top) }
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,spacing:12pt,leading:12pt)
    [THE UNIVERSITY OF NEW HAVEN]
    v(30pt)
    upper(meta.title)
    v(1fr)
    kind
    parbreak()
    [submitted in partial fulfillment]
    parbreak()
    [of the requirements for the degree of]
    if has(get("degree")){parbreak();upper(get("degree"))}
    v(1fr)
    if has(name){[BY];parbreak();name;v(12pt)}
    [University of New Haven]
    parbreak()
    [West Haven, Connecticut]
    if has(get("date")){parbreak();get("date")}
    v(1fr)
  }))
  if work {
    pagebreak(weak:true)
    {
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      align(center,block(width:100%,upper(meta.title)))
      v(12pt)
      [SUBMITTED BY]
      let sign(n,r) = align(right,block(width:62%,{
        v(19pt)
        line(length:100%,stroke:.5pt)
        if has(n){n;parbreak()}
        if has(r){r}
      }))
      sign(name,[])
      [APPROVED BY]
      sign(get("advisor"),if phd{[Committee Chairperson]}else{[Thesis Adviser]})
      for n in get("committee").split(";").filter(x=>x!=""){
        sign(n,[Committee Member])
      }
      sign(get("program_director"),if phd{[Coordinator/Director of the Doctoral Program]}else{[Program Coordinator/Director]})
      sign(get("college_dean"),[Dean of the College])
      sign(get("provost"),[Provost])
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:25%)
    if has(at("dedication")){
      v(3in)
      align(center,at("dedication"))
      pagebreak(weak:true)
    }
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"),top:40pt)}
    if has(at("abstract")){front([ABSTRACT],at("abstract"),top:40pt)}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:2pt,spacing:12pt)
          show outline.entry: set block(above:8pt,below:8pt)
          show outline.entry.where(level:1): e => if e.element.supplement == [Chapter] and e.element.numbering!=none {
            link(e.element.location(),e.indented(none,[#upper(e.prefix() + e.body()) #box(width:1fr,e.fill) #e.page()]))
          }else{e}
          outline(title:none,depth:3,indent:.35in)
        },listed:false,top:70pt)
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{
            set par(first-line-indent:0pt,leading:2pt,spacing:8pt)
            outline(title:none,target:figure.where(kind:k),indent:.35in)
          },top:70pt)
        }
      }
    }
    if has(at("preface")){front([PREFACE],at("preface"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:25%)
    counter(heading).update(0)
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[CHAPTER #numbering("I",n):],supplement:[Chapter])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      block(width:100%,align(center,{
        if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}
        upper(h.body)
      }))
    }
    show heading.where(level:2):set align(left)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    at("body")
    if has(at("endnotes")){heading(level:1,numbering:none,[ENDNOTES]);at("endnotes")}
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){upper(get("reference_title"))}else{[REFERENCES]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:6pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
    if has(at("glossary")){heading(level:1,numbering:none,[GLOSSARY]);at("glossary")}
  }
}
