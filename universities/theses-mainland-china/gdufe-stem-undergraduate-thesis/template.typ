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
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:22mm),numbering:none)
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
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    grid(columns:(1fr,auto),align:left+horizon,
      image("official-wordmark.jpeg",width:74mm),
      if not blind{table(columns:(20mm,39mm),inset:4pt,stroke:.55pt,
        table.cell(rowspan:2,cen([广东财经大学],n:10.5pt,w:"bold")),cen([#g("grad_year",d:"20　　")-JX16-],n:10.5pt),[])}else{[]})
    v(24mm);cen([本科毕业论文（设计）],n:26pt,f:zh-sans,w:"bold")
    v(24mm);cen(meta.title,n:18pt,f:zh-sans,w:"bold")
    if g("subtitle")!=""{v(4pt);cen([——#g("subtitle")],n:16pt,f:zh-sans)}
    v(33mm)
    align(center,table(columns:(35mm,78mm),inset:(x:8pt,y:4pt),stroke:.55pt,align:left+horizon,
      ..([学　院],val("college"),[专　业],g("major"),[班　级],val("class_name"),[学　号],val("student_id"),
      [学生姓名],ns.join("、"),[指导教师],val("advisor"),[提交日期],val("completion")).map(c=>paint(c,n:14pt,l:4pt))))
  })}
  if not blind and g("grade_pdf")!=""{oni-embed-pdf-pages(g("grade_pdf"),pages:(1,))}
  if not blind and g("statements_pdf")!=""{oni-embed-pdf-pages(g("statements_pdf"),pages:range(1,g("statements_pages")+1))}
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
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(1em)]}
    let size=if it.numbering==none{16pt}else{(16pt,15pt,14pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:zh-sans+latin-serif,w:if v==1 or it.numbering==none{"bold"}else{"regular"},l:20pt-size)
    block(width:100%,above:if v==1{20pt}else if v==2{10pt}else{8pt},below:if v==1{20pt}else if v==2{10pt}else{8pt},sticky:true,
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
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    new()
    let f=if en{latin-serif}else{face}
    cen(if en{[Abstract]}else{[内容摘要]},n:16pt,f:if en{latin-serif}else{zh-sans},w:"bold")
    v(20pt);set text(font:f,size:14pt)
    set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
    slots.at(if en{"abstract-en"}else{"abstract"})
    v(1em)
    {set par(first-line-indent:0pt);kw(if en{[Key words: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if body.any(is-root){
    new();cen([目#h(4em)录],n:16pt,f:face,w:"bold");v(25pt)
    show outline.entry:it=>{
      let f=if it.level==1{zh-sans+latin-serif}else{face}
      let weight=if it.level==1{"bold"}else{"regular"}
      text(if it.element.body==[致谢]{link(it.element.location(),it.indented(it.prefix(),it.body()))}else{it},font:f,weight:weight,size:14pt)
    }
    set par(first-line-indent:0pt,leading:11pt,spacing:11pt)
    outline(title:none,depth:3,indent:1em)
  }
  new()
  let header=stack(dir:ttb,spacing:2pt,grid(columns:(1fr,2fr),gutter:12pt,
    paint(if val("college")!=""{[广东财经大学#val("college")]}else{[广东财经大学]},n:9pt,f:zh-sans),
    align(right,paint(meta.title,n:9pt,f:zh-sans))),line(length:100%,stroke:.45pt))
  set page(..sheet,header:header,footer:context cen(counter(page).display("1"),n:10.5pt,f:zh-sans,w:"bold"),header-ascent:11mm,footer-descent:8.5mm)
  counter(page).update(1)
  cen(meta.title,n:18pt,f:zh-sans,w:"bold")
  if g("subtitle")!=""{cen([——#g("subtitle")],n:16pt)}
  v(20pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10.5pt,font:face)
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:zh-sans+latin-serif)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:10.5pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show tabs: f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.cell(colspan:it.columns.len(),inset:0pt,context if here().page() > f.location().page(){
            block(width:100%,inset:(bottom:5pt),align(right,paint([续表#numbering(f.numbering,..counter(tabs).at(f.location()))],n:10.5pt)))
          }),table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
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
    if is-root(c){if ch>0 and g("start_chapters")=="yes"{new()}; ch+=1;reset(); c}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:i=>numbering("1.1",m,i))
      set math.equation(numbering:i=>[（#(m).#i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}

  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix)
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
  if not blind and q("acknowledgements"){
    new()
    set page(..sheet,header:none,footer:none)
    heading([致谢],numbering:none)
    slots.acknowledgements
  }
}
