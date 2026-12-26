#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm),numbering:none)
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
    v(18mm)
    align(center,image("seal.png",width:32mm));v(1em);cen([西安航空学院],n:28pt,f:zh-sans,w:"bold")
    v(12mm);cen([本科毕业设计（论文）],n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:22pt,w:"bold")
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:14pt,l:5pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学　　院],val("college")),([专　　业],g("major")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:14pt,w:"bold"),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:14pt)}
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,target:none)={new();labeled(heading(c,numbering:none,outlined:listed),target:target)}
  let ftr=context cen(counter(page).display("1"),n:10.5pt,f:latin-serif)
  set page(..sheet,header:none,footer:context cen(counter(page).display("I"),n:10.5pt,f:latin-serif),footer-descent:7.5mm)
  counter(page).update(1)
  let mark(..xs)={
    let a=xs.pos()
    if g("division")=="arts"{if a.len() <= 2{numbering(if a.len()==1{"一"}else{"（一）"},a.last())}else if a.last() <= 20{str.from-unicode((if a.len()==3{9351}else{9331})+a.last())}else{numbering(if a.len()==3{"1."}else{"(1)"},a.last())}}else{numbering("1.1",..a)}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{16pt}else{(16pt,14pt,12pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:face,w:if v < 4{"bold"}else{"regular"},l:20pt-size)
    block(width:100%,above:if v==1{0pt}else if v==2{10pt}else{8pt},below:if v==1{20pt}else if v==2{10pt}else{8pt},sticky:true,
      if v==1{align(center,line)}
      else if v>=5{pad(left:24pt,line)}else{line})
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
    let label=if en{[Abstract ]}else{[摘要]}
    let fam=if en{latin-serif}else{face}
    let title=if en{g("title_en")}else{meta.title}
    if title!=""{cen(title,n:16pt,f:fam,w:"bold");v(16pt)}
    
    set text(font:fam,size:12pt)
    set par(first-line-indent:(amount:0em,all:true),leading:8pt,spacing:8pt)
    [#strong([#label#if not en{[：]}else{[: ]}])#slots.at(if en{"abstract-en"}else{"abstract"})]
    v(1em)
    {set par(first-line-indent:0pt);kw(if en{[Key words: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if body.any(is-root){
    new();cen([目　录],n:16pt,f:face,w:"bold");v(18pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:12pt,font:face)
      #h(.35em)#box(width:1fr,it.fill)#h(.35em)#context counter(page).at(it.element.location()).first()
    ]))
    set par(leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:2em)
  }
  new()
  let running-head=stack(dir:ttb,spacing:2pt,cen([西安航空学院本科毕业设计（论文）],n:10.5pt),line(length:100%,stroke:.4pt))
  set page(..sheet,header:running-head,footer:ftr,header-ascent:10.4mm,footer-descent:7.9mm)
  counter(page).update(1)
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
    if is-root(c){if ch>0{new()}; ch+=1;reset(); c}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:i=>numbering("1-1",m,i))
      set math.equation(numbering:i=>[（#(m)-#i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  if not blind and g("thanks_pdf")!=""{new();page(..sheet,header:running-head,footer:ftr,header-ascent:10.4mm,footer-descent:7.9mm,
    background:image("/"+g("thanks_pdf"),page:1,width:210mm,height:297mm),{
      show heading:it=>hide(it.body)
      heading(numbering:none)[致谢]
    })}
  else if not blind and q("acknowledgements"){headline([致谢]);slots.acknowledgements;v(1em);align(right,[手写签名：　　　　　　　\ 日期：　　　　　　　 ])}
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix)
    let first=content.position(is-root)
    if first!=none and first>0{
      let intro=content.slice(0,first)

      content=(content.at(first),)+intro+content.slice(first+1)
    }
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;headline([附录 #numbering("A",a)#h(.6em)#t.body],target:t.at("label",default:none));reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f#i])
        set math.equation(numbering:i=>[(#f#i)],number-align:right)
        t
      }
    }
  }
}
