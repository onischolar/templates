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
  let sz=12pt
  let pitch=27.6pt
  let gap=pitch - sz
  let work=("body","abstract","dedication","acknowledgements","preface","introduction","appendix","bibliography","bib_manual","vita","abbreviations","glossary").any(k=>has(at(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:31.2pt,below:gap,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:(amount:.5in,all:true),leading:2pt,spacing:4pt)
  // The first page's centered folio needs two lines of clearance below all footnotes.
  show footnote.entry:it=>context{
    let pg=here().page()
    let primary-page=query(metadata.where(value:"primary")).any(m=>m.location().page()==pg)
    let notes=query(footnote).filter(n=>n.location().page()==pg)
    if primary-page and notes.len() > 0 and notes.last().location()==it.note.location(){
      pad(bottom:26pt,it)
    }else{it}
  }

  let next()=pagebreak(weak:true)
  let folio-clearance()=place(bottom,float:true,clearance:0pt,block(width:100%,height:26pt,[]))
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let named=not meta.is_blind
  let person(k)=if named{get(k)}else{""}
  let appendix(app)={
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      next()
      metadata("primary")
      folio-clearance()
      v(72pt)
      block(width:100%,above:0pt,below:gap,sticky:true,align(center,{
        [APPENDIX #context counter(heading).at(h.location()).first()]
        parbreak()
        h.body
      }))
    }
    if not nodes(app).any(root){heading(level:1,[Supplementary material])}
    app
  }
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  let cover(abstract:false)={
    set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
    set text(font:("Calibri",)+latin-sans,size:13.5pt)
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
    align(center,block(width:100%,{
      v(140.5pt)
      context{
        let title=emph(meta.title)
        let h=measure(block(width:100%,title)).height
        title
        v(calc.max(10pt,29.5pt - h))
      }
      if has(name){name}
      v(32pt)
      if abstract{[An Abstract of a Thesis]}else{[A Thesis]}
      v(16pt)
      [Submitted in Partial Fulfillment of the]
      v(16pt)
      [Requirements for the Degree of]
      if has(get("degree")){v(16pt);get("degree")}
      if has(get("program")){v(16pt);[In];parbreak();get("program")}
      if has(get("department")){v(16pt);[Department of #get("department")]}
      v(16pt)
      [Central Connecticut State University]
      v(16pt)
      [New Britain, CT]
      if has(get("date")){v(16pt);get("date")}
      if has(person("advisor")){v(16pt);[Thesis Advisor(s): #person("advisor")]}
    }))
  }
  let front(t,b,listed:true)={
    next()
    metadata("primary")
    folio-clearance()
    v(72pt)
    show heading:set block(width:100%,above:0pt,below:2*gap+sz,sticky:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  if has(at("abstract")){
    cover(abstract:true)
    next()
    set page(paper:"us-letter",margin:margins,header:none,footer:none,numbering:none)
    v(72pt)
    show heading:set block(width:100%,above:0pt,below:2*gap+sz,sticky:true)
    heading(level:1,numbering:none,outlined:false,[ABSTRACT])
    at("abstract")
    if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
    next()
  }
  cover()
  if work{
    next()
    counter(page).update(2)
    set page(paper:"us-letter",margin:margins,numbering:"i",header:none,
      footer:context align(center,move(dx:-18pt,counter(page).display("i"))),footer-descent:-12pt)
    if named and has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if named and has(at("dedication")){front([DEDICATION],at("dedication"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
        show outline.entry.where(level:1):set block(above:8pt,below:0pt)
        outline(title:none,depth:5,indent:.3in)
      },listed:false)
    }
    for (title,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
      context if query(figure.where(kind:k)).len()>0{front(title,{
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
        outline(title:none,target:figure.where(kind:k))
      })}
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    next()
    counter(page).update(1)
    let primary()=query(metadata.where(value:"primary")).any(m=>m.location().page()==here().page())
    set page(numbering:"1",header:context if not primary(){align(right,counter(page).display("1"))},header-ascent:20pt,
      footer:context if primary(){align(center,move(dx:-18pt,counter(page).display("1")))},footer-descent:-12pt)
    // The first and last lines of a continued table identify the continuation.
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p==none or p.body.func()!=table or f.caption==none{return f}
      let t=p.body
      let children=t.children
      let head=children.first(default:none)
      if head==none or head.func()!=table.header or children.any(c=>c.func()==table.footer){return f}
      let cols=t.columns.len()
      let fields=t.fields()
      let _=fields.remove("children")
      let marker=("ccsu-table-end",f.location())
      let top-mark=context{
        if here().page() > f.location().page(){
          let n=f.caption.counter.at(f.location()).first()
          block(width:100%,above:0pt,below:14pt,[Table #n, continued.])
        }
      }
      let bottom-mark=context{
        let ends=query(metadata.where(value:marker))
        if ends.len() > 0 and here().page() < ends.first().location().page(){
          block(width:100%,above:0pt,below:0pt,inset:(top:2pt,bottom:8pt),[Table continued on the following page])
        }
      }
      let header=table.header(repeat:true,table.cell(colspan:cols,stroke:none,inset:0pt,top-mark),table.hline(stroke:.6pt),..head.children,table.hline(stroke:.5pt))
      let end-cell=table.cell(colspan:cols,stroke:none,inset:0pt,block(height:0pt,metadata(marker)))
      let footer=table.footer(repeat:true,table.cell(colspan:cols,stroke:none,inset:0pt,bottom-mark))
      block(width:100%,breakable:true,{
        if p.above{p.captions;v(f.gap,weak:true)}
        align(center,table(..fields,header,..children.slice(1),end-cell,footer))
        if not p.above{v(f.gap,weak:true);p.captions}
        if p.note!=none{p.note}
        p.footnotes
      })
    }
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter],outlined:true)
      show heading.where(level:2):set heading(supplement:[Section])
      show heading.where(level:3):set heading(supplement:[Section])
      show heading.where(level:4):set heading(supplement:[Section])
      show heading.where(level:5):set heading(supplement:[Section])
      show heading.where(level:1):h=>{
        next()
        metadata("primary")
        folio-clearance()
        v(72pt)
        block(width:100%,above:0pt,below:2*gap+sz,sticky:true,align(center,{
          [CHAPTER #context counter(heading).at(h.location()).first()]
          parbreak()
          h.body
        }))
      }
      if has(at("introduction")){front([INTRODUCTION],at("introduction"))}
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front(if has(get("reference_title")){get("reference_title")}else{[LITERATURE CITED]},{
        set par(leading:2pt,spacing:4pt)
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:gap)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){appendix(at("appendix"))}
    if named and has(at("vita")){front([BIOGRAPHICAL NOTE],{set par(leading:2pt,spacing:4pt);if has(name){align(center,name);v(14pt)};at("vita")},listed:false)}
  }
}
