#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let who=if blind{()}else{meta.authors.map(x=>x.name)}
  let paper=(top:27.5mm,bottom:25.4mm,left:35.7mm,right:27.7mm)
  let new()=pagebreak(weak:true)
  let year=g("graduation_year")
  let design=g("design",d:false)
  let kind=if design{[本科生毕业设计]}else{[本科生毕业论文]}
  let pieces(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chap(h)=h.func()==heading and h.at("depth",default:1)==1 and h.at("outlined",default:true)
  let body=pieces(slots.body)
  let mid(x,n:16pt,f:zh-sans,w:"bold")=align(center,text(size:n,font:f,weight:w,x))
  let folio(p)=context mid(counter(page).display(p),n:9pt,f:latin-serif,w:"regular")
  let leaf(content)=page(paper:"a4",margin:paper,header:none,footer:none,numbering:none,content)
  let field(v)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),v)
  set document(title:meta.title,author:who)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not blind{
    if g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
    leaf({
      set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
      v(.10fr)
      align(center,image("tju-wordmark.svg",width:0.4 * (210mm - 35.7mm - 27.7mm)))
      v(21pt)
      mid(kind,n:22pt)
      v(.50fr)
      align(center,image("tju-emblem.svg",width:0.4 * (210mm - 35.7mm - 27.7mm)))
      v(.30fr)
      grid(columns:(53pt,1fr),column-gutter:5pt,align:left+top,
        text(size:16pt,font:zh-sans,weight:"bold",[题目：]),field(text(size:16pt,font:zh-sans,weight:"bold",meta.title)))
      v(.65fr)
      let values=(([学　　院],g("school")),([专　　业],g("major")),([年　　级],g("cohort")),
        ([姓　　名],who.join("、")),([学　　号],g("student_id")),([指导教师],g("advisor")))
      align(center,block(width:106mm,text(size:16pt,weight:"bold",grid(
        columns:(82pt,1fr),column-gutter:6pt,row-gutter:10pt,
        ..values.map(((l,v))=>(l,field([#v]))).flatten(),
      ))))
      v(.8fr)
    })
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(32pt)
      mid([独创性声明],n:22pt,f:zh-serif)
      set text(size:16pt,top-edge:16pt,bottom-edge:0pt)
      set par(leading:12pt,spacing:12pt)
      v(22pt)
      [本人声明：所呈交的毕业设计（论文），是本人在指导教师指导下，进行研究工作所取得的成果。除文中已经注明引用的内容外，本毕业设计（论文）中不包含任何他人已经发表或撰写过的研究成果。对本毕业设计（论文）所涉及的研究工作做出贡献的其他个人和集体，均已在论文中作了明确的说明。本毕业设计（论文）原创性声明的法律责任由本人承担。]
      v(20pt)
      align(right,[论文作者签名：　　　　　　　　　#linebreak()　　年　　月　　日])
      v(28pt)
      [本人声明：本毕业设计（论文）是本人指导学生完成的研究成果，已经审阅过论文的全部内容。]
      v(20pt)
      align(right,[论文指导教师签名：　　　　　　　　#linebreak()　　年　　月　　日])
    })}
  }
  set page(paper:"a4",margin:paper,header:none,footer:folio("I"),numbering:"I",footer-descent:10pt)
  counter(page).update(1)
  let tags(label,ks,en:false)=if ks.len()>0{
    v(20pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
    [#text(size:14pt,weight:"bold",label)#(if en{ks.map(s=>upper(s.first())+s.slice(s.first().len())).join(", ")}else{ks.join("，")})]
  }
  if "abstract" in slots{
    mid([摘　要],n:22pt,f:zh-serif)
    v(16pt)
    slots.abstract
    tags([关键词：],meta.keywords_list)
    new()
  }
  if "abstract-en" in slots{
    mid([ABSTRACT],n:22pt,f:latin-serif)
    v(16pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    tags([KEY WORDS: ],meta.keywords_en_list,en:true)
    new()
  }
  let hnum(..ns)={
    let a=ns.pos()
    if a.len()==1{[第#numbering("一",a.first())章#h(1em)]}else{[#numbering("1.1",..a)#h(1em)]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-sans,size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,spacing:0pt,leading:8pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:1):set text(size:15pt,top-edge:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:30pt,below:30pt)
  show heading.where(level:2):set block(above:20pt,below:20pt)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  if body.any(chap){
    mid([目　录])
    v(16pt)
    show outline.entry:it=>link(it.element.location(),block(below:8pt,{
      set text(font:zh-serif,size:12pt)
      set par(first-line-indent:0pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.2em)#box(width:1fr,it.fill)#it.page()])
    }))
    outline(title:none,depth:3,indent:2em)
    new()
  }
  let run=[天津大学#if year!=""{[#(year)届]}本科生毕业设计（论文）]
  set page(header:mid(run,n:10.5pt,f:zh-serif,w:"regular"),header-ascent:25pt,footer:folio("1"),numbering:"1")
  counter(page).update(1)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:9.5pt,spacing:0pt)
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.element.location(),r.element.body)}else{r}
  show super:r=>{
    let b=r.body
    let m=b.at("children",default:(b,)).map(x=>x.at("text",default:"")).join().match(regex("^\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]$"))
    if m==none{r}else{super("["+m.captures.first()+"]"+m.captures.last())}
  }
  show figure.caption:c=>{
    let last=pieces(c.body).at(-1,default:[])
    let src=g("figure_sources",d:(:)).at(c.body.at("text",default:""),default:"")
    show text:t=>if src!="" and last.func()==text and last.text==t.text{[#t#super(src)]}else{t}
    c
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show table:set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
  show figure.where(kind:table):f=>context{
    let token=("tju-table-start",f.location());show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let continued=context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page(){let n=counter(figure.where(kind:table)).at(f.location()).first();align(center,[表#numbering(f.numbering,n)（续）]);v(4pt)}}
        table(columns:t.columns,align:t.align,table.header(table.cell(colspan:t.columns.len(),inset:0pt,continued),
          table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:1.2pt))
      }else{t}
    }
    f
  }
  let put(x,k,pat:"1-1")={
    set figure(numbering:n=>numbering(pat,calc.max(1,k),n))
    set math.equation(numbering:n=>[(#numbering(pat,calc.max(1,k),n))],supplement:[])
    x
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let k=0
  for x in body{
    if chap(x){if k>0{new()};k+=1;reset();v(30pt);x}else{put(x,k)}
  }
  let section(t,c)={new();v(30pt);heading(t,numbering:none);c}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))
  }
  if "appendix" in slots{
    section([附　录],{
      let ns=pieces(slots.appendix)
      let k=0
      if not ns.any(chap){reset()}
      for x in ns{
        if chap(x){
          if k>0{new()};k+=1;reset()
          let t=heading(level:2,numbering:none,[附录#numbering("A",k)　#x.body])
          let m=x.at("label",default:none)
          if m==none{t}else{[#t#m]}
        }else{put(x,k,pat:"A-1")}
      }
    })
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
}
