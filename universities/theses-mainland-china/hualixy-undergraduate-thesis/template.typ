#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:25mm),numbering:none)
  let new()=pagebreak(weak:true)
  let paint(c,n:12pt,f:face,w:"regular",l:6pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:false)
    c
  }
  let cen(c,..a)=align(center,paint(c,..a))
  let leaf(c)=page(..sheet,header:none,footer:none,c)
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(18mm)
    cen([广州华立学院],n:36pt,f:zh-sans,w:"bold")
    v(12mm);cen([本科生毕业论文（设计）],n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:22pt,w:"bold")
    
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:22pt,l:8pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学　　院],val("college")),([专　　业],g("major")),([班　　级],val("class_name")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:22pt,w:"bold"),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:14pt)}
  })}
  if not blind and g("originality_pdf")!=""{oni-embed-pdf-pages(g("originality_pdf"),pages:(1,))}
  else if not blind and q("originality"){leaf({
    v(10mm);cen([原创性声明],n:16pt,f:zh-sans,w:"bold");v(2em)
    set text(size:14pt);set par(leading:7pt,spacing:7pt)
    slots.at("originality")
    v(2em);[论文作者签名：　　　　　　　日期：]
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,source:none)={new();keep-label(source,heading(c,numbering:none,outlined:listed))}
  let ftr=context cen(counter(page).display("1"),n:9pt,f:latin-serif)
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    numbering("1.1",..a)
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{16pt}else{(18pt,15pt,14pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:zh-sans+latin-serif,w:"bold",l:if v==1{8pt}else{size/2})
    block(width:100%,above:9pt,below:if v==1{18pt}else{8pt},sticky:true,
      if v==1 and false and it.body!=[参考文献：]{align(center,line)}
      else if v>=4 and false{pad(left:24pt,line)}else{line})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  let rh=stack(dir:ttb,spacing:1.6pt,cen([广州华立学院本科生毕业论文（设计）],n:9pt),line(length:100%,stroke:1pt),line(length:100%,stroke:.35pt))
  set page(..sheet,header:rh,header-ascent:9mm,footer:context cen(counter(page).display("I"),n:9pt,f:latin-serif),footer-descent:11mm)
  counter(page).update(1)
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    new()
    {show heading: it=>cen(it.body,n:18pt,f:if en{latin-serif}else{zh-sans},w:"bold")
      heading(numbering:none,outlined:true,if en{[Abstract]}else{[摘　要]})}
    v(18pt)
    set text(size:12pt,font:if en{latin-serif}else{face})
    set par(leading:6pt,spacing:6pt)
    slots.at(if en{"abstract-en"}else{"abstract"})
    v(1em);if en{if meta.keywords_en_list.len()>0{parbreak();[#strong([Keywords: ])#meta.keywords_en_list.join(", ")]}}else{kw([关键词：])}
  }
  abstract(false);abstract(true)
  if q("symbols"){headline([物理量名称及符号表]);slots.symbols}
  if body.any(is-root){
    new();cen([目　录],n:18pt,f:zh-sans,w:"bold");v(18pt)
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{zh-sans+latin-serif}else{face})
      #h(.5em)#box(width:1fr,it.fill)#h(.5em)#context {
        let cut=query(<huali-start>).at(0,default:none)
        numbering(if cut!=none and it.element.location().page()>=cut.location().page(){"1"}else{"I"},..counter(page).at(it.element.location()))
      }
    ]))
    outline(title:none,depth:3,indent:1em)
  }
  new()
  set page(..sheet,header:rh,footer:ftr,header-ascent:9mm,footer-descent:11mm)
  counter(page).update(1)
  [#metadata(none)<huali-start>]
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show tabs: f=>{
    let token=("table-start",f.location())
    show figure.caption: c=>{[#metadata(token)];c}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let repeat=table.cell(colspan:it.columns.len(),inset:0pt,context{
          let start=query(metadata).find(x=>x.value==token)
          if start!=none and here().page()>start.location().page() and f.numbering!=none{
            align(right, [表 #numbering(f.numbering,..counter(tabs).at(f.location()))（续表）]);v(4pt)
          }
        })
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(repeat,table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1.35pt))
      }else{it}
    }
    f
  }
  
  let reset()={counter(pics).update(0);counter(tabs).update(0);counter(math.equation).update(0)}
  let ch=0
  for c in body{
    if is-root(c){ if ch>0{new()};ch+=1;reset(); if c.body==[结论]{keep-label(c,heading(numbering:none,c.body))}else{c}}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:i=>numbering("1-1",m,i))
      set math.equation(numbering:i=>[（#(m)-#i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  if not blind and q("acknowledgements"){headline([致谢]);slots.acknowledgements}
  
  if q("appendix"){
    let a=0
    let original=nodes(slots.appendix)
    let first=original.position(is-root)
    let content=if first==none{original}else{
      let prefix=original.slice(0,first)
      let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
    }
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;headline([附录 #numbering("A",a)#h(.6em)#text(size:0pt)[ ]#t.body],source:t);reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
