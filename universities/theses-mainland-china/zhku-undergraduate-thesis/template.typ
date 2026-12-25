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
  let sheet=(paper:"a4",margin:(x:24mm,y:24mm),numbering:none)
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
    v(27mm);cen([仲恺农业工程学院],n:26pt,f:zh-kai,w:"bold")
    v(12mm);cen(if g("genre")=="design"{[毕#h(.22em)业#h(.22em)设#h(.22em)计]}else{[毕#h(.22em)业#h(.22em)论#h(.22em)文]},n:55pt,f:zh-kai,w:"bold")
    v(20mm);cen(meta.title,n:22pt,f:zh-kai,l:8pt)
    if g("subtitle")!=""{v(6pt);align(right,paint([——#g("subtitle")],n:18pt,f:zh-kai))}
    v(21mm)
    let row(l,c)=(paint(l,n:18pt,f:zh-kai,w:"bold"),paint(c,n:15pt))
    align(center,block(width:81%,grid(columns:(43mm,1fr),row-gutter:6pt,align:left+top,
      ..(row([姓　　名],ns.join("、")),row([院（系）],val("college")),row([专业班级],val("class_major")),
      row([学　　号],val("student_id")),row([指导教师],val("advisor")),row([职称／职务],val("advisor_post")),
      row([论文答辩日期],val("completion"))).flatten())))
    v(13mm);cen([仲恺农业工程学院教务部制],n:16pt,f:zh-kai,w:"bold")
  })}
  if g("title_en")!=""{leaf({
    v(3mm);cen(g("title_en"),n:16pt,f:latin-serif,w:"bold")
    v(7mm);cen(val("author_en"),n:16pt,f:latin-serif)
    v(7mm);cen(val("college_en"),n:16pt,f:latin-serif)
    cen([Zhongkai University of Agriculture and Engineering],n:16pt,f:latin-serif)
    cen([Guangzhou, China],n:16pt,f:latin-serif)
    if val("supervisor_en")!=""{v(25mm);cen([Supervisor:  #val("supervisor_en")],n:16pt,f:latin-serif,w:"bold")}
  })}
  if not blind and g("undertaking_pdf")!=""{oni-embed-pdf-pages(g("undertaking_pdf"),pages:(1,))}
  else if not blind{leaf({
    cen([学生承诺书],n:16pt,w:"bold");v(18pt)
    [本人郑重承诺：所呈交的毕业论文（设计）是本人在导师的指导下独立进行研究所取得的成果。除了文中已用特别标志加以标记的引述内容之外，本论文（设计）不含有任何其他个人或集体已经发表或撰写的研究成果。对本文研究做出过重要贡献的个人或集体，均已在文中以明确的方式标明。若在毕业论文（设计）的各项检查、评比中被发现有抄袭、剽窃或其他的违规行为，本人愿按学校有关规定接受处理，并承担相应的法律责任。]
    v(20mm);align(right,paint([学生（签名）：　　　　　　 \ 年　　　月　　　日]))
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let body=nodes(slots.body)
  let headline(c,listed:true,source:none)={new();keep-label(source,heading(c,numbering:none,outlined:listed))}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    if a.len() <= 4{numbering("1.1",..a)}else{numbering(if a.len()==5{"（1）"}else{"①"},a.last())}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(1em)]}
    let size=if v==1{14pt}else{12pt}
    let line=paint([#x#it.body],n:size,f:if v <= 2{zh-sans+latin-serif}else{zh-kai+latin-serif},w:"regular",l:size/2)
    block(width:100%,above:6pt,below:6pt,sticky:true,
      if it.numbering==none{align(center,line)}else{line})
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
    let fam=if en{latin-serif}else{face}
    cen(if en{[Abstract]}else{[摘#h(4em)要]},n:if en{16pt}else{14pt},f:if en{latin-serif}else{zh-sans},w:if en{"bold"}else{"regular"})
    v(12pt)
    set text(font:fam)
    slots.at(if en{"abstract-en"}else{"abstract"})
    v(1em)
    {set par(first-line-indent:0pt);kw(if en{[Key words: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if body.any(is-root){
    new()
    set page(..sheet,header:none,footer:context cen(counter(page).display("I"),n:10.5pt,f:latin-serif))
    counter(page).update(1)
    cen([目#h(4em)录],n:14pt,f:zh-sans);v(12pt)
    show outline.entry:set text(size:12pt,font:face)
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt)
    outline(title:none,depth:4,indent:1em)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif))
  counter(page).update(1)
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:zh-strong)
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
  if q("conclusion"){headline([讨论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参#h(1em)考#h(1em)文#h(1em)献]);render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix)
    let k=content.position(is-root)
    if k!=none and k>0{
      let pre=content.slice(0,k)

      content=(content.at(k),)+pre+content.slice(k+1)
    }
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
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
  if not blind and q("acknowledgements"){headline([致谢]);slots.acknowledgements}
  if not blind and g("grade_pdf")!=""{oni-embed-pdf-pages(g("grade_pdf"),pages:(1,))}
}
