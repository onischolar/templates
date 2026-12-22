#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let authors=if blind or m("authors")==none{()}else{m("authors").map(x=>x.at("name",default:"")).filter(x=>x!="")}
  let topic=m("title")
  let head-num(..ns)={
    let xs=ns.pos();let n=xs.last()
    if xs.len()==1{numbering("一、",n)}
    else if xs.len()==2{numbering("（一）",n)}
    else if xs.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  }
  set document(title:topic,author:authors)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:7.8pt,spacing:7.8pt,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  align(center,block(width:100%)[
    #set par(leading:10.4pt,spacing:10.4pt,first-line-indent:0pt,justify:false)
    #text(topic,size:16pt,font:zh-serif+latin-serif,weight:"bold")
  ])
  if authors.len()>0 {
    v(4pt)
    align(center,text(authors.join("　"),size:9pt,font:zh-kai+latin-serif))
  }
  v(10pt)
  set heading(numbering:head-num)
  show heading:set par(first-line-indent:0pt,justify:false,leading:7.8pt,spacing:7.8pt)
  show heading.where(level:1):set text(size:12pt,font:zh-sans+latin-serif,weight:"bold")
  show heading.where(level:2):set text(size:12pt,font:zh-kai+latin-serif,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  s("body")
  if has(s("bibliography")) {
    v(8pt)
    align(center,text([参考文献],font:zh-sans,weight:"bold"))
    render-bib(s("bibliography"),size:10.5pt)
  }
  if has(s("appendix")) {
    v(8pt)
    align(center,text([附录],font:zh-sans,weight:"bold"))
    s("appendix")
  }
}
