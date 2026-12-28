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

  let named=not meta.is_blind
  let person(k)=if named{get(k)}else{""}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1

  let font=("Times New Roman",)+latin-serif
  let language="en"
  let gap=15.6pt
  let margin=(left:if get("binding")=="bound"{1.5in}else{1in},right:1in,top:1in,bottom:1in)
  let numbering-align=if get("folio")=="right"{right+bottom}else{center+bottom}
  let work=("body","abstract","acknowledgements","preface","dedication","appendix","bibliography","bib_manual","endnotes","abbreviations","symbols","introduction").any(k=>has(at(k)))
  set page(paper:"us-letter",margin:margin,numbering:"1",number-align:numbering-align,header:none)

  set text(font:font,lang:language,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:2*gap,below:gap,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front(t,b,listed:true)={next();show heading:set block(width:100%,above:0pt,below:gap,sticky:true);heading(level:1,numbering:none,outlined:listed,t);b}
  let chapter(h)={next();block(width:100%,above:0pt,below:gap,sticky:true,[#if h.numbering!=none{[#counter(heading).at(h.location()).first(). ]}#h.body])}
  let appendix(app)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,above:0pt,below:gap,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])
    }
    show heading.where(level:2):set heading(supplement:[Section])
    show heading.where(level:3):set heading(supplement:[Section])
    show heading.where(level:4):set heading(supplement:[Section])
    show heading.where(level:5):set heading(supplement:[Section])
    if not nodes(app).any(root){heading(level:1,[Supplementary material])}
    app
  }
  let refs()={
    if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:gap)}else{at("bib_manual")}
  }

  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    v(1fr)
    text(size:14pt,weight:"bold",meta.title)
    v(28pt)
    if has(name){[by];parbreak();name}
    v(1fr)
    [A Thesis]
    parbreak()
    [Submitted in Partial Fulfillment of the Requirements]
    parbreak()
    [for the Degree of]
    if has(get("degree")){parbreak();get("degree")}
    if has(get("department")){parbreak();get("department")}
    v(1fr)
    [Kutztown University of Pennsylvania]
    if has(get("date")){parbreak();get("date")}
    v(1fr)
  }))
  if work{
    if named and has(get("copyright_year")) and has(name){
      next()
      align(center+horizon,block(width:100%,{set par(first-line-indent:0pt);[Copyright © #get("copyright_year") by #name];parbreak();[All rights reserved.]}))
    }
    if has(at("abstract")){front([Abstract],at("abstract"))}
    if named and has(at("dedication")){front([Dedication],at("dedication"))}
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("preface")){front([Preface],at("preface"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{set par(first-line-indent:0pt,leading:3pt,spacing:gap);show outline.entry.where(level:1):set block(above:gap,below:0pt);outline(title:none,depth:5,indent:.28in)},listed:false)
    }
    for (t,k) in (([List of Tables],table),([List of Figures],image)){
      context if query(figure.where(kind:k)).len()>0{front(t,{set par(first-line-indent:0pt,leading:3pt,spacing:gap);outline(title:none,target:figure.where(kind:k))})}
    }
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    if has(at("symbols")){front([List of Symbols],at("symbols"))}
    next()
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter],outlined:true)
      show heading.where(level:1):h=>chapter(h)
      if has(at("introduction")){front([Introduction],at("introduction"))}
      at("body")
    }
    if has(at("appendix")){appendix(at("appendix"))}
    if has(at("endnotes")){front([Endnotes],{set par(leading:2pt,spacing:2pt);at("endnotes")})}
    if has(at("bibliography")) or has(at("bib_manual")){front(if has(get("reference_title")){get("reference_title")}else{[References]},{set par(leading:2pt,spacing:2pt);refs()})}
  }
}
