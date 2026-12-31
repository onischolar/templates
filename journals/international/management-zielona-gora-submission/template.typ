#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let blind = meta.is_blind
  let font = ("Book Antiqua",) + latin-serif
  let san = ("Arial",) + latin-sans
  set document(title: meta.title, author: if blind {()} else {meta.authors.map(a => a.name)})
  set page(paper: "a4", margin: 25mm)
  set text(font: font, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: 5mm)
  set heading(numbering: "1.1")
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  set table(align: (x,y) => if x == 0 {left+top} else {center+top})
  show table: set text(size: 8pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show table.header: set text(weight: "bold")
  set figure.caption(position: top, separator: [. ])
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2pt)
  show figure.caption: set align(center)
  show figure.caption: set block(width: 100%, sticky: true, above: 5pt, below: 4pt)
  show: oni-figures.with(layout: p => {
    p.captions
    p.body
    if has(p.note) {
      block(above:4pt,align(center, text(font: san, size: 9pt, p.note)))
    }
    p.footnotes
  })
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  set math.equation(numbering: "(1)")
  let sec(t,b,num:true) = {
    if has(b) {
      heading(level: 1, numbering: if num {"1.1"} else {none}, t)
      b
    }
  }
  block(width:100%, below: 12pt, {
    set par(first-line-indent:0pt, justify:false)
    text(font:san,size:11pt,weight:"bold",meta.title)
    if not blind {
      for a in meta.authors {
        parbreak()
        a.name
        if has(a.at("affiliation",default:"")) { [ — #a.affiliation] }
        if has(a.at("email",default:"")) { [; #a.email] }
        if has(a.at("orcid",default:"")) { [; ORCID: #a.orcid] }
      }
    }
  })
  if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-findings","abstract-value-added").any(k=>has(s(k))) {
    block(width:100%, {
      set par(first-line-indent:0pt,justify:true)
      strong([Abstract])
      parbreak()
      s("abstract")
      for (k,t) in (("abstract-background","Research background and purpose"),("abstract-methods","Design/methodology/approach"),("abstract-findings","Findings"),("abstract-value-added","Value added and limitations")) {
        if has(s(k)) { parbreak(); [#strong(t): #s(k)] }
      }
    })
  }
  if meta.keywords_list.len()>0 {
    block(width:100%, [#strong[Keywords:] #meta.keywords_list.join(", ")])
  }
  if has(meta.at("jel",default:"")) {
    block(width:100%, [#strong[JEL Classification:] #meta.jel])
  }
  sec("Introduction",s("introduction"))
  s("body")
  sec("Literature review / Theoretical background",s("literature-review"))
  sec("Methods",s("methods"))
  sec("Results",s("results"))
  sec("Discussion",s("discussion"))
  sec("Conclusions",s("conclusion"))
  sec("Concluding summary",s("concluding-summary"))
  if not blind {
    sec("Acknowledgment",s("acknowledgements"),num:false)
    sec("Funding",s("funding"),num:false)
    sec("Competing interests",s("competing-interests"),num:false)
  }
  sec("Declaration of Generative AI and AI-assisted technologies in the writing process",s("ai-declaration"),num:false)
  if has(s("bibliography")) {
    sec("References",{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      s("bibliography")
    },num:false)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    let ap-head(..ns)=[Appendix #numbering("A.1",..ns.pos())]
    set heading(numbering:ap-head)
    let appnum(n)=[#numbering("A",counter(heading).get().first())#n]
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>[(#appnum(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
}
