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
  let sheet=(paper:"a4",margin:(y:25.4mm,x:31.7mm),numbering:none)
  let new()=pagebreak(weak:true)
  let paint(c,n:12pt,f:face,w:"regular",l:6pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:false)
    c
  }
  let cen(c,..a)=align(center,paint(c,..a))
  let leaf(c)=page(paper:"a4",margin:26mm,header:none,footer:none,c)
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(11mm)
    align(center,grid(columns:(23mm,87mm),column-gutter:7mm,align:horizon,
      image("official-emblem.png",width:23mm),image("official-wordmark.png",width:87mm)))
    v(28mm);cen([本科生毕业论文（设计）],n:32pt,f:zh-sans,w:"regular")
    v(25mm)
    let row(l,c)=(paint(l,n:15pt,w:"bold"),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),paint(c,n:15pt)))
    align(center,block(width:84%,grid(columns:(32mm,1fr),row-gutter:9pt,align:(right+top,left+top),
      ..(row([题　目：],meta.title),row([姓　名：],ns.join("、")),row([学　号：],val("student_id")),
      row([学　院：],val("college")),row([专　业：],g("major")),row([班　级：],val("class_name")),
      row([指导教师：],[#val("advisor") #if val("advisor_post")!=""{[(#val("advisor_post"))]}]),
      row([完成时间：],val("completion"))).flatten())))
    v(1fr);cen([新疆农业大学教务处 制],n:12pt,f:zh-sans,w:"bold")
  })}
  if not blind and g("grade_pdf")!=""{oni-embed-pdf-pages(g("grade_pdf"),pages:(1,))}
  if not blind and g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"),pages:range(1,g("task_pages")+1))}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,source:none)={new();keep-label(source,heading(c,numbering:none,outlined:listed))}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    numbering("1.1",..a)
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{15pt}else{(14pt,12pt,12pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:if v <= 2{zh-sans+latin-serif}else{zh-fangsong+latin-serif},w:"regular",l:18pt-size)
    block(width:100%,above:if v==1{9pt}else{6pt},below:if v==1{9pt}else{6pt},sticky:true,
      if it.numbering==none{align(center,line)}
      else{line})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  if body.any(is-root){
    new();cen([目#h(2em)录],n:18pt,f:zh-sans,w:"bold");v(18pt)
    show outline.entry:set text(font:face,size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:1em)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:9pt,f:latin-serif),footer-descent:8mm)
  counter(page).update(1)
  cen(meta.title,n:18pt,f:zh-sans,w:"bold")
  if g("subtitle")!=""{v(6pt);cen([——#g("subtitle")],n:16pt,f:zh-sans)}
  if not blind and ns.len()>0{v(9pt);cen([#ns.join("、")#if val("advisor")!=""{[#h(2em)指导教师：#val("advisor")]}],n:12pt)}
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    if en{v(16pt);if g("title_en")!=""{cen(g("title_en"),n:18pt,f:latin-serif,w:"bold")};v(16pt)}else{v(16pt)}
    set text(font:if en{latin-serif}else{face},size:if en{14pt}else{12pt})
    set par(leading:if en{7pt}else{6pt},spacing:if en{7pt}else{6pt})
    if not en {
      show heading:it=>hide(it.body)
      heading(if g("genre")=="design"{[设计总说明]}else{[摘要]},numbering:none)
    }
    [#text(if en{if g("genre")=="design"{[Design Description: ]}else{[Abstract: ]}}else{if g("genre")=="design"{[设计总说明：]}else{[摘要：]}},font:if en{latin-serif}else{zh-sans},weight:"bold")#slots.at(if en{"abstract-en"}else{"abstract"})]
    {set par(first-line-indent:0pt);kw(if en{[Keywords: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if q("abstract") or q("abstract-en"){new()}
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
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.cell(colspan:it.columns.len(),inset:0pt,context if here().page() > f.location().page(){block(width:100%,inset:(bottom:5pt),{
            align(right,paint([续表#numbering(f.numbering,..counter(tabs).at(f.location()))],n:10.5pt))
          })}),table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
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
    if is-root(c){ch+=1;reset(); c}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:i=>numbering("1.1",m,i))
      set math.equation(numbering:i=>[（#(m).#i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if q("end-notes"){headline([注释]);slots.at("end-notes")}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix);let k=content.position(is-root);if k!=none{let p=content.slice(0,k);let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};content=a+(content.at(k),)+intro+content.slice(k+1)}
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;headline([附#numbering("A",a)#h(.6em)#text(size:0pt)[ ]#t.body],source:t);reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
  if not blind and q("acknowledgements"){headline([谢　辞]);slots.acknowledgements}
}
