#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:4):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:4):set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:5):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:6):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>context {
    if c.kind in (table,image){
      block(width:100%,sticky:true,{
        set par(leading:12pt,spacing:12pt,first-line-indent:0pt)
        align(left,[#strong[#c.supplement#if c.numbering != none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
      })
    }else{c}
  }
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  if work and has(at("abstract")){
    v(1in)
    align(center,[ABSTRACT])
    v(12pt)
    {
      set par(first-line-indent:(amount:.5in,all:true))
      at("abstract")
    }
    pagebreak(weak:true)
  }
  align(center,block(width:100%,{
    v(1in)
    meta.title
    v(1fr)
    [A Thesis]
    parbreak()
    [Presented to]
    parbreak()
    [The Faculty#if has(get("school")){[ of #get("school")]}]
    parbreak()
    [Abilene Christian University]
    v(1fr)
    [In Partial Fulfillment]
    parbreak()
    [Of the Requirements for the Degree]
    if has(get("degree")){parbreak();get("degree")}
    v(1fr)
    if has(name){[By];parbreak();name}
    if has(get("date")){parbreak();get("date")}
  }))
  if work{
    let front(t,b,listed:false)={
      pagebreak(weak:true)
      v(1in)
      if listed {heading(level:1,numbering:none,outlined:true,t)} else {align(center,block(width:100%,t))}
      v(12pt)
      b
    }
    if has(at("dedication")){pagebreak(weak:true);align(center+horizon,at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if has(get("copyright_year")){pagebreak(weak:true);align(center+horizon,[© Copyright by #name (#get("copyright_year"))#linebreak()All Rights Reserved])}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:none)
    front([TABLE OF CONTENTS],{
      set par(leading:6pt,spacing:6pt)
      show outline.entry: it => {
        if it.element.func() == heading and it.element.level == 1 and it.element.supplement != [Appendix] {
          link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
        } else { it }
      }
      outline(title:none,depth:5)
    })
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:50%)
    context{
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)),listed:true)}
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:"I.",supplement:[Chapter])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      v(1in)
      align(center,block(width:100%,{
        if it.numbering!=none{context [CHAPTER #counter(heading).display("I")];linebreak()}
        upper(it.body)
      }))
    }
    oni-run-in-headings(at("body"),levels:(5,6))
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      let parts = at("appendix").at("children", default: (at("appendix"),))
      let many = parts.filter(p => p.func() == heading and p.at("level", default: p.at("depth",default:1)) == 1).len() > 1
      show heading.where(level:1):set heading(numbering: n=>if many { [APPENDIX #numbering("A",n):] } else { [APPENDIX:] },supplement:[Appendix])
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        v(1in)
        context{
          let many=query(heading.where(supplement:[Appendix],level:1)).len() > 1
          align(center,block(width:100%,{
            [APPENDIX#if many{[ #counter(heading).display("A")]}]
            linebreak()
            it.body
          }))
        }
      }
      oni-run-in-headings(at("appendix"),levels:(5,6))
    }
  }
}
