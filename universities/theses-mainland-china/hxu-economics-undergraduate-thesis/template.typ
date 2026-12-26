#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,left:28mm,right:25mm),numbering:none)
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
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(1fr);cen(meta.title,n:16pt,f:zh-sans,w:"bold")
    if g("subtitle")!=""{v(8pt);cen([——#g("subtitle")],n:14pt)}
    if not blind and ns.len()>0{v(16mm);cen(ns.join("、"),n:14pt)}
    v(1fr)
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true)={new();heading(c,numbering:none,outlined:listed)}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if v==1{14pt}else{12pt}
    let line=paint([#x#it.body],n:size,f:face,w:"bold",l:22pt-size)
    block(width:100%,above:10pt,below:10pt,sticky:true,
      if it.numbering==none{align(center,line)}else{pad(left:2em,line)})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  if body.any(is-root){
    new();cen([目　录],n:16pt,f:zh-sans,w:"bold");v(16pt)
    show outline.entry:set text(size:12pt,font:face)
    set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
    outline(title:none,depth:3,indent:0pt)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif),footer-descent:10mm)
  counter(page).update(1)
  cen(meta.title,n:16pt,f:zh-sans,w:"bold")
  if g("subtitle")!=""{cen([——#g("subtitle")],n:14pt)}
  if not blind and ns.len()>0{v(8pt);cen(ns.join("、"))}
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    v(16pt)
    if en and g("title_en")!=""{cen(g("title_en"),n:16pt,f:latin-serif,w:"bold");v(12pt)}
    [#text(if en{[Abstract: ]}else{[摘要：]},font:if en{latin-serif}else{zh-sans},weight:"bold")#slots.at(if en{"abstract-en"}else{"abstract"})]
    {set par(first-line-indent:0pt);kw(if en{[Keywords: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  v(16pt)
  set footnote(numbering:i=>{let ns=query(footnote);let n=ns.at(i - 1,default:none);if n==none{[［注］]}else{let all=ns.filter(x=>x.location().page()==n.location().page());if all.len()==1{[［注］]}else{let j=ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len();[［注#j］]}}})
  set footnote.entry(separator:line(length:50%,stroke:.5pt))
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:9pt,font:zh-strong,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show tabs: f=>{
    show table:set text(size:9pt,font:face)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1.35pt))
      }else{it}
    }
    f
  }
  show raw.where(block:true):it=>block(above:6pt,inset:(left:24pt),{
    set text(size:10.5pt,font:face)
    set par(leading:5.25pt,spacing:5.25pt)
    it
  })
  let reset()={counter(pics).update(0);counter(tabs).update(0);counter(math.equation).update(0)}
  let ch=0
  for c in body{
    if is-root(c){ch+=1;if g("object_numbering")=="chapter"{reset()};c}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:if g("object_numbering")=="chapter"{i=>numbering("1.1",m,i)}else{"1"})
      set math.equation(numbering:if g("object_numbering")=="chapter"{i=>[(#m.#i)]}else{"(1)"},number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论与展望]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{new();{show heading:it=>block(width:100%,below:10pt,cen(it.body,n:9pt,w:"bold"));heading([参考文献],numbering:none)};render-bib(slots.bibliography,size:9pt,leading:13pt,entry-spacing:13pt)}
  if not blind and q("acknowledgements"){headline([致谢]);slots.acknowledgements}
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix);
      let k=content.position(is-root);
      if k!=none{let p=content.slice(0,k);
      let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
      let a=if j==none{()}else{(p.at(j),)};
      let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};
      content=a+(content.at(k),)+intro+content.slice(k+1)}
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;new();tagged-h(t,heading([附#numbering("A",a)#h(.6em)#t.body],numbering:none));reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
