#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,left:40mm,right:20mm),numbering:none)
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
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(18mm)
    cen([云南艺术学院],n:28pt,f:zh-sans,w:"bold")
    v(12mm);cen([本科毕业论文],n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:16pt,w:"bold")
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:14pt,l:5pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学　　院],val("college")),([专　　业],g("major")),([班　　级],val("class_name")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:14pt,w:"bold"),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:14pt)}
  })}
  if not blind and g("integrity_pdf")!=""{oni-embed-pdf-pages(g("integrity_pdf"),pages:range(1,g("integrity_pages")+1))}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,source:none)={new();preserve-heading(source,heading(c,numbering:none,outlined:listed))}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=12pt
    let line=paint([#x#it.body],n:size,f:if v==1{zh-sans+latin-serif}else{zh-kai+latin-serif},w:"regular",l:12pt)
    block(width:100%,above:if v==1{24pt}else{12pt},below:if v==1{24pt}else{12pt},sticky:true,
      if v==1 and it.body!=[参考文献]{align(center,line)}else{pad(left:2em,line)})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  if body.any(is-root){
    new();cen([目　录],n:16pt,f:face,w:"bold");v(16pt)
    show outline.entry:set text(font:face,size:12pt)
    set par(leading:12pt,spacing:12pt)
    outline(title:none,depth:2,indent:1em)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif),footer-descent:10mm)
  counter(page).update(1)
  cen(meta.title,n:22pt,w:"bold")
  if g("subtitle")!=""{pad(left:2em,cen([——#g("subtitle")],n:15pt))}
  if not blind and ns.len()>0{v(12pt);cen(ns.join("、"))}
  if q("abstract"){
    v(24pt)
    show heading:it=>hide(it.body)
    heading([摘要],numbering:none,outlined:true)
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt)
    [#text([摘#h(1em)要：],font:zh-sans,weight:"bold")#slots.abstract]
    parbreak()
    [#text([关键词：],font:zh-sans,weight:"bold")#meta.keywords_list.join("；")]
  }
  set footnote(numbering:"①")
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:context if query(pics).len()==1{[附图]}else{[图]})
  show tabs:set figure(supplement:context if query(tabs).len()==1{[附表]}else{[表]})

  show figure.caption:set text(size:10.5pt,font:zh-kai)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show tabs: f=>{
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
    if is-root(c){ch+=1;c}
    else{
      let m=calc.max(1,ch)
      set math.equation(numbering:"(1)",number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结语]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{heading([参考文献],numbering:none);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix)
    let first=content.position(is-root)
    if first==none{headline([附录 A]);a+=1;reset()}
    else{
      let prefix=content.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      content=(content.at(first),)+prefix+content.slice(first+1)
    }
    for t in content{
      if is-root(t){a+=1;headline([附#numbering("A",a)#h(.6em)#t.body],source:t);reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
  if not blind and q("acknowledgements"){headline([致谢]);set text(font:zh-fangsong+latin-serif);slots.acknowledgements}
}
