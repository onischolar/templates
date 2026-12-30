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
  let sheet=(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm),numbering:none)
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
    v(28mm)
    cen([华南农业大学珠江学院],n:28pt,f:zh-kai,w:"bold")
    v(2mm);cen([毕业论文（设计）],n:28pt,f:zh-kai,w:"bold")
    v(17mm);cen(meta.title,n:22pt,f:zh-sans+latin-serif,w:"bold");if g("subtitle")!=""{cen([——#g("subtitle")],n:16pt,f:zh-sans+latin-serif)}
    v(30mm)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),align(left,paint(c,n:14pt,f:zh-kai+latin-serif)))
    align(center,block(width:75%,grid(columns:(35mm,1fr),align:left+top,row-gutter:8pt,
      ..(([学　　院],val("college")),([年级专业],val("grade_major")),([学　　号],val("student_id")),([学生姓名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:14pt,f:zh-kai+latin-serif),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:16pt,f:zh-sans)}
  })}
  if not blind and g("integrity_pdf")!=""{oni-embed-pdf-pages(g("integrity_pdf"),pages:range(1,g("integrity_pages")+1))}
  else if not blind{leaf({
    cen([华南农业大学珠江学院本科学生毕业论文（设计）学术诚信声明],n:14pt,f:zh-sans,w:"bold");v(12pt)
    table(columns:(35mm,1fr,21mm,1fr),inset:5pt,stroke:.45pt,
      [学号],val("student_id"),[姓名],ns.join("、"),
      [年级专业],table.cell(colspan:3,val("grade_major")),
      [毕业论文（设计）题目],table.cell(colspan:3,meta.title))
    block(width:100%,stroke:.45pt,inset:7pt,{
    cen([学生诚信声明],n:12pt,f:zh-sans,w:"bold")
    [本人所呈交的毕业论文（设计），是本人在指导教师指导下独立完成的。除毕业论文（设计）中已经注明引用的内容外，本毕业论文（设计）不包含任何其他个人或集体已经正式发表的学术和研究成果，不存在剽窃、抄袭等学术不端行为。如有违反，本人接受学院规定的处分并承担相应的法律责任。特此声明！]
    v(18mm);align(right,paint([学生（签名）：　　　　　　 \ 年　　　月　　　日]))
    })
    block(width:100%,stroke:.45pt,inset:7pt,{
    cen([指导教师诚信声明],n:12pt,f:zh-sans,w:"bold")
    [经过本人认真核查，该同学的毕业论文（设计）是在本人指导下独立完成的。除毕业论文（设计）中已经注明引用的内容外，本毕业论文（设计）不包含任何其他个人或集体已经正式发表的学术和研究成果，不存在剽窃、抄袭等学术不端行为。特此声明！]
    v(18mm);align(right,paint([指导教师（签名）：　　　　　 \ 年　　　月　　　日]))
    })
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true,source:none)={new();preserve-heading(source,heading(c,numbering:none,outlined:listed))}
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    if g("division")=="arabic"{numbering("1.1",..a)}else{numbering(("一、","（一）","1、","（1）").at(calc.min(a.len(),4)-1),a.last())}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=14pt
    let line=paint([#x#it.body],n:size,f:zh-sans+latin-serif,w:"regular",l:size/2)
    block(width:100%,above:8pt,below:7pt,sticky:true,
      if it.body==[参考文献：]{align(center,paint(it.body,n:9pt,f:zh-sans))}else if it.numbering==none{align(center,line)}else{line})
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
    let f=if en{latin-serif}else{zh-kai}
    let n=if en{12pt}else{10.5pt}
    if not en{cen(meta.title,n:22pt,f:zh-sans+latin-serif,w:"bold");v(18pt)}
    set text(font:f,size:n)
    set par(leading:if en{6pt}else{5.25pt},spacing:if en{6pt}else{5.25pt},first-line-indent:(amount:2em,all:true))
    [#text(if en{[Abstract: ]}else{[摘要：]},font:if en{latin-serif}else{zh-sans},weight:"bold")#slots.at(if en{"abstract-en"}else{"abstract"})]
    {set par(first-line-indent:0pt);kw(if en{[Keywords: ]}else{[关键词：]},english:en)}
  }
  abstract(false);abstract(true)
  if body.any(is-root){
    new();cen([目　录],n:16pt,f:face,w:"bold");v(16pt)
    show outline.entry:it=>text(it,font:if it.level==1{zh-sans+latin-serif}else{face},size:if it.level==1{14pt}else{12pt})
    set par(leading:6pt,spacing:6pt)
    outline(title:none,depth:4,indent:1em)
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:9pt,f:latin-serif),footer-descent:8mm)
  counter(page).update(1)
  if q("design-description"){heading([设计说明],numbering:none);slots.at("design-description")}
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
    let token=("table-start",f.location())
    show figure.caption: c=>{[#metadata(token)];c}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let repeat=table.cell(colspan:it.columns.len(),inset:0pt,context{
          let start=query(metadata).find(x=>x.value==token)
          if start!=none and here().page()>start.location().page() and f.numbering!=none{
            align(right, [续表 #numbering(f.numbering,..counter(tabs).at(f.location()))]);v(4pt)
          }
        })
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(repeat,table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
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
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献：]);render-bib(slots.bibliography,size:9pt,leading:4.5pt,entry-spacing:4.5pt)}
  if not blind and q("student-works"){headline([相关科研成果]);slots.at("student-works")}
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
      if is-root(t){a+=1;headline([附#numbering("A",a)#h(.6em)#text(size:0pt)[ ]#t.body],source:t);reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f#i])
        set math.equation(numbering:i=>[（#f.#i）],number-align:right)
        t
      }
    }
  }
}
