#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(
    repeat-caption: true,
    continued: (i,last) => if i > 0 {
      block({[（续）];v(4pt)})
    },
  )
  show: oni-figures
  let m(key) = meta.at(key, default:"")
  let s(key) = slots.at(key, default:none)
  let filled(value) = value not in (none,"",[])
  let signed = not meta.is_blind
  let authors = if signed {meta.authors} else {()}
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let field(value, font:zh-serif, size:12pt, weight:"regular", position:left, before:5pt, after:5pt) = if filled(value) {
    block(width:100%,above:before,below:after,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(position,value)
    })
  }
  if filled(m("column")) {field(m("column"),font:zh-strong,size:10.5pt)}
  field(meta.title,font:zh-strong,size:22pt,weight:"bold",position:center,after:12pt)
  if filled(m("subtitle")) {field(m("subtitle"),size:15pt,position:center,after:10pt)}
  if authors.len()>0 {
    field(authors.map(a=>a.name).join("　"),font:zh-kai,size:13pt,position:center,after:14pt)
  }
  set heading(numbering:none)
  show heading:set text(font:zh-strong,size:13pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:(x,y)=>if y==0 {center+top} else {left+top})
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  s("body")
  if filled(s("appendix")) {
    heading(numbering:none)[附录]
    s("appendix")
  }
  if signed {
    if filled(m("author_bio")) {
      field([（作者为#m("author_bio")）],size:11pt,position:right)
    } else if authors.len()>0 {
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(filled)).flatten().dedup()
      if units.len()>0 {field([（作者单位：#units.join("；")）],size:11pt,position:right)}
    }
    if filled(m("funding")) {field([基金项目：#m("funding")],size:10.5pt)}
    if filled(m("contact")) {field([联系方式：#m("contact")],size:10.5pt)}
    if filled(s("acknowledgements")) {field([致谢：#s("acknowledgements")],size:10.5pt)}
  }
  if filled(s("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)
  }
}
