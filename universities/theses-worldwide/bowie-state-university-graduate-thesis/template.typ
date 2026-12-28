#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","copyright").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let sz=if get("font_size")=="10"{10pt}else if get("font_size")=="11"{11pt}else{12pt}
  let font=if get("font")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set text(font:font,lang:"en",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(leading:sz*1.3,spacing:sz*1.3,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:sz,below:sz,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  let phd=get("document_kind")=="dissertation"
  let kind=if phd{[Dissertation]}else{[Thesis]}
  set page(paper:"us-letter",margin:1in,numbering:none)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
    v(1fr)
    strong(meta.title)
    v(2.6fr)
    if has(name){name}
    v(1.4fr)
    [A #kind Submitted in Partial Fulfillment of the Requirements for the Degree]
    if has(get("degree")){parbreak();get("degree")}
    if has(get("department")){parbreak();get("department")}
    parbreak()
    [Bowie State University]
    if has(get("date")){parbreak();get("date")}
    v(1fr)
  }))
  if work{
    pagebreak(weak:true)
    counter(page).update(2)
    set page(numbering:"i",header:context align(right,counter(page).display("i")),footer:none)
    heading(level:1,numbering:none,[Signature Page])
    align(center,block(width:100%,{
      set par(first-line-indent:0pt)
      meta.title
      if has(name){parbreak();name}
    }))
    let sign(n,r)=align(center,block(width:78%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      v(26pt)
      line(length:100%,stroke:.5pt)
      if has(n){n;[ — ]}
      r
    }))
    sign(get("advisor"),[Committee Chair])
    for n in get("committee").split(";").filter(s=>s!=""){sign(n,[Committee Member])}
    sign(get("graduate_dean"),[Dean of the Graduate School])
    if has(at("acknowledgements")){front([Acknowledgement],at("acknowledgements"))}
    if has(at("dedication")){front([Dedication],at("dedication"))}
    if has(get("copyright_year")) or has(at("copyright")){
      front([Copyright],{
        align(center,{if has(name) and has(get("copyright_year")){[Copyright © #get("copyright_year") by #name]};if has(at("copyright")){parbreak();at("copyright")}})
      })
    }
    if has(at("abstract")){front([Abstract],at("abstract"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
          align(right,[Page])
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{
            set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
            align(right,[Page])
            outline(title:none,target:figure.where(kind:k))
          })
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",header:context align(right,counter(page).display("1")),footer:none)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[Chapter #n:],supplement:[Chapter])
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      front(if has(get("reference_title")){get("reference_title")}else{[References]},{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:sz,entry-spacing:sz)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
    if has(at("endnotes")){front([Endnotes],at("endnotes"))}
  }
}
