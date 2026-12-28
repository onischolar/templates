#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:1pt,spacing:1pt,justify:true)
  set heading(numbering:none)
  show heading: set text(size:10pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt,weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic")
  show heading: set par(first-line-indent:0pt,justify:false,leading:1pt)
  show heading: set block(width:100%,above:22pt,below:11pt,sticky:true)
  set math.equation(numbering:"(1)")
  set footnote(numbering:page-footnotes("[1]"))
  set footnote.entry(separator:line(length:50%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  set figure(gap:5pt)
  show figure:set block(above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption: it=>context if it.kind in (table,image) {
    block(width:100%,sticky:true,{
      set text(size:10pt)
      set par(first-line-indent:0pt,justify:false,leading:1pt)
      align(center,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}:] #it.body])
    })
  } else {it}
  show ref: r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and r.supplement==auto {
      link(r.target,[(#if f.kind==image{[Fig.]}else{[Tab.]} #numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first()))])
    }else{r}
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  show raw.where(block:true):oni-raw-block
  if has(meta.title){
    block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))
    v(22pt)
  }
  if authors.len()>0 {
    for (i,a) in authors.enumerate(){
      if i>0{v(11pt)}
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
        align(center,{
          a.name
          for u in a.affiliation_list{
            let uid=u.at("name",default:"")
            if has(uid){linebreak();uid}
          }
          let email=a.at("email",default:"")
          if has(email){linebreak();email}
        })
      })
    }
    v(33pt)
  }
  if available("abstract"){
    block(width:100%,above:11pt,below:22pt,{
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt)
      pad(x:.75in,[#strong[Abstract:] #s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:11pt,pad(x:.75in,text(size:9pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])))}
  if available("body"){s("body")}
  if available("appendix"){
    heading(numbering:none)[Appendix]
    s("appendix")
  }
  if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:9pt,leading:1pt,entry-spacing:1pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and (available("acknowledgements") or available("funding")){
    block(width:100%,above:22pt,below:11pt,sticky:true,strong[Acknowledgements])
    set text(size:9pt)
    if available("acknowledgements"){s("acknowledgements");parbreak()}
    if available("funding"){s("funding")}
  }
}
