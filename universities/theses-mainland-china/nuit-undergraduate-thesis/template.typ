#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:25mm),numbering:none)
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
    cen([广东东软学院],n:28pt,f:zh-sans,w:"bold")
    v(12mm);cen([本科毕业设计（论文）],n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:22pt,w:"bold")
    if g("title_en")!=""{v(1em);cen(g("title_en"),n:16pt,f:latin-serif)}
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:14pt,l:5pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学　　院],val("college")),([专　　业],g("major")),([班　　级],val("class_name")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),([导师职称],val("advisor_title")),).map(((l,c))=>(paint(l,n:14pt,w:"bold"),fld(c))).flatten())))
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
  if not blind and g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
  else if not blind and q("authorization"){leaf({
    v(10mm);cen([版权使用授权声明],n:16pt,f:zh-sans,w:"bold");v(2em)
    set text(size:14pt);set par(leading:7pt,spacing:7pt)
    slots.at("authorization")
    v(2em);[论文作者签名：　　　　　　　日期：]
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true)={new();heading(c,numbering:none,outlined:listed)}
  let ftr=context cen(counter(page).display("1"),n:9pt,f:latin-serif)
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章]}else if a.len()==4{numbering("(a)",a.last())}else{numbering("1.1",..a)}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{16pt}else{(22pt,16pt,14pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:zh-sans+latin-serif,w:"bold",l:if v==1{2pt}else{size/2})
    block(width:100%,above:if v==1{0pt}else{6pt},below:if v==1{22pt}else{6pt},sticky:true,
      if v==1 and true and it.body!=[参考文献：]{align(center,line)}
      else if v>=4 and true{pad(left:24pt,line)}else{line})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  let abstract(en)=if q(if en{"abstract-en"}else{"abstract"}){
    headline(if en{[Abstract]}else{[摘要]},listed:false)
    set text(size:14pt,font:if en{latin-serif}else{face})
    set par(leading:7pt,spacing:7pt)
    slots.at(if en{"abstract-en"}else{"abstract"})
    v(1em);kw(if en{[Keywords: ]}else{[关键词：]},english:en)
  }
  if g("language")=="en"{abstract(true);abstract(false)}else{abstract(false);abstract(true)}
  if body.any(is-root){
    headline([目　录],listed:false)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:14pt,weight:if it.level<=2{"bold"}else{"regular"},font:if it.level==1{zh-sans}else{face})
      #h(.35em)#box(width:1fr,it.fill)#h(.35em)#context counter(page).at(it.element.location()).first()
    ]))
    set par(leading:7pt,spacing:7pt)
    outline(title:none,depth:3,indent:2em)
  }
  if g("print_mode")=="duplex"{pagebreak(weak:true,to:"odd")}else{new()}
  set page(..sheet,header:stack(dir:ttb,spacing:2pt,cen([广东东软学院本科毕业设计（论文）],n:9pt),line(length:100%,stroke:.4pt)),footer:ftr,header-ascent:10.4mm,footer-descent:7.9mm)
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
      set figure(numbering:i=>numbering("1.1",m,i))
      set math.equation(numbering:i=>[（#(m)-#i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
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
      if is-root(t){a+=1;new();labelled-heading(t,heading([附#numbering("A",a)#h(.6em)#t.body],numbering:none,outlined:true));reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f.#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
