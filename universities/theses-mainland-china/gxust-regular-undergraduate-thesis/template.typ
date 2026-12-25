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
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,x:25mm),numbering:none)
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
    v(15mm)
    cen([广西科技大学],n:29pt,f:zh-kai,w:"bold");v(5pt);cen([Guangxi University of Science and Technology],n:16pt,f:latin-serif)
    
    v(12mm);cen(if g("genre")=="design"{[本科毕业设计说明书]}else{[本科毕业论文]},n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen([课题名称：#meta.title],n:20pt,w:"bold")
    
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:14pt,l:5pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学院（部）],val("college")),([专　　业],g("major")),([班　　级],val("class_name")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:14pt,w:"bold"),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:14pt)}
  })}
  if not blind and g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"),pages:range(1,calc.max(1,g("task_pages",d:1))+1))}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,target:none)={new();labeled(heading(c,numbering:none,outlined:listed),target:target)}
  let ftr=context cen(counter(page).display("1"),n:9pt,f:latin-serif)
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    let k=g("numbering_scheme")
    if k=="han"{numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())}
    else if k=="chapter"{numbering(("第一章","第一节","一、","（一）").at(calc.min(a.len(),4)-1),a.last())}
    else{numbering("1.1",..a)}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{16pt}else{(16pt,15pt,14pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:if v>=4{face}else{zh-sans+latin-serif},w:"bold",l:if v==1{16pt}else{size/2})
    block(width:100%,above:8pt,below:if v==1{24pt}else{6pt},sticky:true,
      if v==1 and true and it.body!=[参考文献：]{align(center,line)}
      else if v>=4 and false{pad(left:24pt,line)}else{line})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  if not blind and g("statements_pdf")!=""{oni-embed-pdf-pages(g("statements_pdf"),pages:(1,))}
  else if not blind and (q("originality") or q("authorization")){leaf({
    set text(font:face,size:12pt);set par(leading:6pt,spacing:6pt)
    cen([独创性声明],n:16pt,w:"bold");v(1em);slots.at("originality",default:[]);v(1em);[签名：　　　　　日期：]
    v(2em);cen([授权声明],n:16pt,w:"bold");v(1em);slots.at("authorization",default:[]);v(1em);[签名：　　　　　日期：];parbreak();[指导教师签名：　　　　　日期：]
  })}
  set page(..sheet,header:none,footer:context cen(counter(page).display("I"),n:9pt,f:latin-serif),footer-descent:7.5mm)
  counter(page).update(1)
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    new();cen(if en{[ABSTRACT]}else{[摘要]},n:16pt,f:if en{latin-serif}else{zh-sans},w:"bold");v(1em)
    set text(size:12pt,font:if en{latin-serif}else{face})
    set par(leading:6pt,spacing:6pt)
    slots.at(if en{"abstract-en"}else{"abstract"})
    v(1em);kw(if en{[Keywords: ]}else{[关键词：]},english:en)
  }
  abstract(false);abstract(true)
  if body.any(is-root){headline([目　录],listed:false);outline(title:none,depth:3,indent:1em)}
  new()
  set page(..sheet,header:context {
    let start=query(<gxust-body-start>).at(0,default:none)
    let folio=if start==none{1}else{here().page() - start.location().page() + 1}
    let line=if calc.odd(folio){[广西科技大学本科毕业设计（论文）]}
    else{[#ns.join("、")　　#meta.title]}
    block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),cen(line,n:10.5pt,f:zh-sans+latin-serif))
  },footer:ftr,header-ascent:10mm,footer-descent:7.5mm)
  counter(page).update(1);[#metadata(none)<gxust-body-start>]
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:14pt,font:zh-sans+latin-serif)
  show figure.caption.where(position:top):set text(size:10.5pt)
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
  
  let reset()={counter(pics).update(0);counter(tabs).update(0);counter(math.equation).update(0)}
  let ch=0
  for c in body{
    if is-root(c){if ch>0{new()};ch+=1;if g("figure_numbering")!="continuous"{reset()};c}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:i=>if g("figure_numbering")=="continuous"{numbering("1",i)}else{numbering("1-1",m,i)})
      set math.equation(numbering:i=>if g("figure_numbering")=="continuous"{[（式 #i）]}else{[（式 #(m)-#i）]},number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  if not blind and q("acknowledgements"){headline([致　谢]);slots.acknowledgements}
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix);let k=content.position(is-root);if k!=none{let p=content.slice(0,k);let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};content=a+(content.at(k),)+intro+content.slice(k+1)}
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;headline([附录 #numbering("A",a)#h(.6em)#t.body],target:t.at("label",default:none));reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
