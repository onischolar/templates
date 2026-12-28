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
  set page(paper:"us-letter",margin:1in)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt, first-line-indent: 0pt, justify: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt)
  show heading:set text(weight:"regular")
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure.caption:c=>context{
    if c.kind==table{
      block(width:100%,sticky:true,{
        set par(leading:0pt,spacing:6pt,first-line-indent:0pt)
        align(left,[#c.supplement#if c.numbering != none{[ #c.counter.display(c.numbering)]}#linebreak()#emph(c.body)])
      })
    }else if c.kind==image{
      block(width:100%,sticky:true,{
        set par(leading:0pt,spacing:6pt,first-line-indent:0pt)
        align(left,[#emph[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}.] #c.body])
      })
    }else{c}
  }
  align(center,block(width:100%,{
    v(.75in)
    {
      set par(leading:0pt,spacing:0pt)
      upper(meta.title)
    }
    if has(name){v(40pt);[by];v(32pt);upper(name)}
    v(1fr)
    [A DISSERTATION]
    v(12pt)
    {
      set par(leading:0pt,spacing:0pt)
      [Presented to the Faculty of the University of the Incarnate Word]
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of]
    }
    if has(get("degree")){v(24pt);upper(get("degree"))}
    v(12pt)
    [UNIVERSITY OF THE INCARNATE WORD]
    if has(get("date")){v(12pt);get("date")}
  }))
  if work{
    pagebreak(weak:true)
    set page(numbering:"i",footer:none,header:context align(right,counter(page).display("i")),header-ascent:50%)
    if has(name) or has(get("copyright_year")){
      align(center+horizon,block(width:100%,{
        set par(leading:0pt,spacing:0pt)
        [Copyright by]
        if has(name){linebreak();name}
        if has(get("copyright_year")){linebreak();get("copyright_year")}
      }))
      pagebreak(weak:true)
    }
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      v(.75in)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"),listed:false)}
    if has(at("dedication")){front([DEDICATION],at("dedication"),listed:false)}
    if has(at("abstract")){
      pagebreak(weak:true)
      v(.75in)
      align(center,block(width:100%,{
        set par(leading:0pt,spacing:0pt)
        upper(meta.title)
        if has(name) or has(get("degree_abbr")){v(24pt);[#name#if has(get("degree_abbr")){if has(name){[, ]};get("degree_abbr")}]}
        v(12pt)
        [University of the Incarnate Word#if has(get("copyright_year")){[, #get("copyright_year")]}]
      }))
      v(24pt)
      set par(first-line-indent:(amount:.5in,all:false))
      at("abstract")
    }
    front([TABLE OF CONTENTS],{
      set par(leading:0pt,spacing:12pt)
      show outline.entry: it => {
        if it.element.func() == heading and it.element.level == 1 {
          link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
        } else { it }
      }
      outline(title:none,depth:3)
    },listed:false)
    context{
      let app = query(heading.where(supplement:[Appendix],level:1))
      let lim = if app.len() > 0 { app.first().location().page() } else { 100000 }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).any(f=>f.location().page() < lim){
          front(t,{
            show outline.entry:e=>if e.element.location().page() < lim{e}else{[]}
            outline(title:none,target:figure.where(kind:k))
          })
        }
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:none,header:context {
      if not query(metadata.where(value:"uiw-appendix-separator")).any(m=>m.location().page()==here().page()){align(right,counter(page).display("1"))}
    })
    set par(first-line-indent:(amount:.5in,all:true))
    if has(at("preface")){heading(level:1,numbering:none,[PREFACE]);at("preface")}
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      align(center,block(width:100%,upper(it.body)))
    }
    oni-run-in-headings(at("body"))
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:0pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      context{
        if query(heading.where(supplement:[Appendix],level:1)).len() > 1{
          pagebreak(weak:true)
          metadata("uiw-appendix-separator")
          {
            show heading:it=>align(center+horizon,block(width:100%,it.body))
            heading(level:1,numbering:none,[Appendices])
          }
          pagebreak(weak:true)
        }
      }
      counter(heading).update(0)
      let parts = at("appendix").at("children", default: (at("appendix"),))
      let many = parts.filter(p => p.func() == heading and p.at("level", default: p.at("depth",default:1)) == 1).len() > 1
      show heading.where(level:1):set heading(numbering: if many { "A" } else { n=>[Appendix] },supplement:[Appendix])
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        context{
          let many=query(heading.where(supplement:[Appendix],level:1)).len() > 1
          align(center,block(width:100%,{
            [Appendix#if many{[ #counter(heading).display("A")]}]
            linebreak()
            it.body
          }))
        }
      }
      oni-run-in-headings(at("appendix"))
    }
  }
}
