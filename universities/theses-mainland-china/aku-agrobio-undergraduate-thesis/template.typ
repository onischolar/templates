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
  let sheet=(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:none)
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
    v(10mm)
    align(left,block(width:59mm,table(columns:(20mm,39mm),stroke:.45pt,inset:4pt,align:center+horizon,
      paint([学　号],n:14pt,f:zh-sans),paint(val("student_id"),n:12pt),
      paint([分类号],n:14pt,f:zh-sans),paint(g("classification"),n:12pt))))
    v(23mm);align(center,grid(columns:(26mm,54mm),align:horizon,
      image("official-emblem.png",width:26mm),image("official-wordmark.png",width:54mm)))
    v(10mm);cen([本科毕业论文],n:26pt,w:"bold")
    v(17mm);cen([题目：#meta.title],n:16pt,w:"bold");if g("subtitle")!=""{cen([——#g("subtitle")],n:15pt)}
    v(22mm)
    let row(l,c)=(paint(l,n:14pt,w:"bold"),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cen(c,n:14pt,w:"bold")))
    align(center,block(width:86%,grid(columns:(44mm,1fr),row-gutter:10pt,
      ..(row([二 级 学 院：],[现代农业与生物科技学院]),row([专 业 班 级：],[#g("major") #val("class_name")]),
         row([学 生 姓 名：],ns.join("、")),row([指导教师（职称）：],[#val("advisor") #if val("advisor_post")!=""{[(#val("advisor_post"))]}]),
         row([提 交 时 间：],val("completion"))).flatten())))
  })}
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else if not blind{leaf({
    cen([本科毕业论文（设计）独创性声明],n:16pt,w:"bold")
    v(1em)
    [本人声明所呈交的本科毕业论文（设计）是我个人在指导教师的指导下独立进行研究工作取得的研究结果。尽我所知，除文中已经注明引用的内容和致谢的地方外，本论文（设计）不包含其他个人或集体已经发表或撰写过的研究成果，也不包含本人或他人已申请学位或其他用途使用过的成果。对本论文（设计）的研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示谢意。\ 如违反此声明，一切后果与法律责任均由本人承担。]
    v(1.5em);paint([学生签名：　　　　　　　日期：　　年　　月　　日])
    v(2em)
    cen([本科毕业论文（设计）知识产权说明],n:16pt,w:"bold")
    v(1em)
    [本人在指导教师的指导下所完成的本科毕业论文（设计）及相关成果，知识产权归属安康学院。本人同意安康学院保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文（设计）被查阅和借阅。本人保证，在毕业离开安康学院后，发表或者使用本毕业论文（设计）及其相关的工作成果时，将以安康学院为第一署名单位，否则，愿意按《中华人民共和国著作权法》等有关规定接受处理，并承担法律责任。]
    v(1.5em);paint([学生签名：　　　　　　　日期：　　年　　月　　日])
    v(1em);paint([指导教师签名：　　　　　日期：　　年　　月　　日])
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true)={new();heading(c,numbering:none,outlined:listed)}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    numbering("1.1",..a)
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if v==1{14pt}else{12pt}
    let line=paint([#x#it.body],n:size,f:face,w:if v <= 2{"bold"}else{"regular"},l:20pt-size)
    block(width:100%,above:if v==1{10pt}else{8pt},below:if v==1{10pt}else{8pt},sticky:true,
      if it.numbering==none{align(center,line)}else{pad(left:2em,line)})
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
    let f=if en{latin-serif}else{zh-kai+latin-serif}
    let n=if en{12pt}else{12pt}
    let tt=if en{g("title_en")}else{meta.title}
    if tt!=""{cen(tt,n:if en{14pt}else{16pt},f:if en{latin-serif}else{face},w:"bold")}
    let st=g(if en{"subtitle_en"}else{"subtitle"})
    if st!=""{cen([——#st],n:if en{12pt}else{15pt},f:if en{latin-serif}else{face})}
    if en{
      if val("authors_en")!=""{v(6pt);cen(val("authors_en"),n:12pt,f:latin-serif)}
      if val("advisor_en")!=""{cen(val("advisor_en"),n:12pt,f:latin-serif)}
      cen([(School of Modern Agriculture and Biotechnology, Ankang University, Ankang, Shaanxi 725000, China)],n:12pt,f:latin-serif)
    }else{
      if ns.len()>0{v(7pt);cen(ns.join("、"),n:14pt,f:zh-kai)}
      cen([(安康学院现代农业与生物科技学院，陕西安康，725000)],n:14pt,f:zh-kai+latin-serif)
    }
    v(18pt)
    set text(font:f,size:n)
    set par(leading:8pt,spacing:8pt,first-line-indent:(amount:if en{0em}else{2em},all:true))
    [#text(if en{[Abstract: ]}else{[摘　要：]},font:if en{latin-serif}else{zh-sans},weight:"bold")#slots.at(if en{"abstract-en"}else{"abstract"})]
    {set par(first-line-indent:0pt);kw(if en{[Keywords: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if body.any(is-root){
    new();cen([目　录],n:18pt,f:zh-sans,w:"bold");v(16pt)
    show outline.entry:set text(font:face,size:12pt)
    set par(leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:2em)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif),footer-descent:8mm)
  counter(page).update(1)
  set footnote(numbering:"①")
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:latin-serif+zh-serif,weight:"bold")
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
  if q("conclusion"){headline([结论与展望]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{new();{show heading:it=>block(width:100%,below:10pt,cen(it.body,n:12pt,f:zh-sans));heading([参考文献],numbering:none)};render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
  if not blind and q("acknowledgements"){new();{show heading:it=>block(width:100%,below:10pt,cen(it.body,n:14pt,w:"bold"));heading([致　谢],numbering:none)};set text(font:zh-kai+latin-serif);slots.acknowledgements}
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix);let first=content.position(is-root)
    if first!=none and first>0{
      let intro=content.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      content=(content.at(first),)+intro+content.slice(first+1)
    }
    if not content.any(is-root){headline([附录 A]);a+=1;reset()}
    for t in content{
      if is-root(t){a+=1;new();tagged-h(t,heading([附#numbering("A",a)#h(.6em)#text(size:0pt)[ ]#t.body],numbering:none));reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
