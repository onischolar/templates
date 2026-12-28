#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry: none
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm))
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let sec(..x)={
    let a=x.pos();let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i．]}else{[（#i）]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    v(6mm);align(center,image("wordmark.png",width:105mm));v(18mm)
    cen([毕 业 论 文],n:26pt)
    v(1fr);cen([题目：#meta.title],n:22pt)
    v(1.05fr)
    let rows=(("姓　　名",ns.join("、")),("学　　号",p("student_id")),("学　　院",p("college")),("专　　业",g("major")),("指导教师",p("advisor")))
    align(center,block(width:84mm,grid(columns:(29mm,1fr),row-gutter:11pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,font:face,size:14pt),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),
        cen(v,n:14pt,f:face,w:"regular")))).flatten())))
    v(1.15fr);cen([定稿日期　#p("finish_date")],n:14pt,f:face,w:"regular");v(.3fr)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else if "declaration" in slots{leaf(slots.declaration)}
    else{leaf({
      set text(size:14pt,font:face)
      set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:12pt,justify:true)
      v(24mm);cen([声　明],n:18pt,f:face);v(14mm)
      [本人郑重声明所呈交的论文是我个人在指导老师的指导下进行的研究工作及取得的研究成果，不存在任何剽窃、抄袭他人学术成果的现象。本人确保在论文写作中严格遵守学术行为规范，未使用人工智能技术取代论文写作，符合学术诚信要求。]
      parbreak()
      [我同意（　　）/不同意（　　）本论文作为学校的信息资料使用。]
      v(26mm);align(right,[论文作者（签名）　　　　　　　　　]);v(8mm)
      align(right,[年　　　月　　　日])
    })}
  }
  let chaptered=nodes(slots.body).any(root)
  set page(..paper,header:none,footer:none,numbering:none)
  set heading(numbering:sec)
  show heading:it=>{
    let l=it.level
    let s=(16pt,14pt,10.5pt).at(l - 1,default:10.5pt)
    set text(font:sans,size:s,weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l==1{18pt}else{if l==2{25pt}else{11pt}},below:6pt,it))
  }
  let section(t,c,break-page:true)={if break-page{new()};heading(t,numbering:none);c}
  let kw(t,x,sep,f:face,n:14pt)=if x.len()>0{
    v(n);block({set par(first-line-indent:0pt)
    set text(font:f,size:n);text(t,font:if f==latin-sans{latin-sans}else{sans},weight:"bold");x.join(sep)})
  }
  let first=true
  let nt=counter("sufe-endnote")

  show footnote:n=>{
    nt.step()
    context{
      let i=nt.get().first()
      [#metadata((i,n.body))<sufe-endnote>]
      link(label("sufe-endnote-"+str(i)),super([#i]))
    }
  }
  if "abstract" in slots{
    cen(meta.title);v(16pt);cen([摘　要]);v(16pt)
    {set text(size:14pt);set par(leading:7pt,spacing:7pt);slots.abstract}
    kw([关键词：],meta.keywords_list,"；")
    first=false
  }
  if "abstract-en" in slots{
    if not first{new()}
    if meta.at("title_en",default:"")!=""{cen(meta.at("title_en",default:""),f:latin-sans);v(14pt)}
    cen([Abstract],n:14pt,f:latin-sans);v(14pt)
    {set text(font:latin-sans,size:10.5pt,lang:"en");slots.at("abstract-en")}
    kw([Key Words: ],meta.keywords_en_list,"; ",f:latin-sans,n:10.5pt)
    first=false
  }
  if chaptered{
    if not first{new()}
    cen([目录]);v(22pt)
    {set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    outline(title:none,depth:3,indent:1.25em)}
    first=false
  }
  if not first{new()}
  set page(..paper,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:face,w:"regular"),footer-descent:6.85mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face,w:"regular");v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:5pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:"（1）",number-align:right)
  show math.equation:set par(leading:0pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      link(e.location(),[式#numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  let notes=context {
    let items=query(<sufe-endnote>)
    if items.len()>0{
      new();heading([注释],numbering:none)
      for q in items{
        let (i,b)=q.value
        [#metadata(i)#label("sufe-endnote-"+str(i))]
        block({set par(first-line-indent:0pt);link(q.location(),[#i.]);h(1em);b})
      }
    }
  }
  let series(xs,ap:false)={
    let j=0
    if ap and not xs.any(root){heading([附录],numbering:none);j=1}
    for x in xs{
      if root(x){
        j+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
      set figure(numbering:i=>numbering(if ap{"A-1"}else{"1-1"},calc.max(1,j),i))
      x
    }
  }
  series(nodes(slots.body))
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:4pt))
  }
  if "survey" in slots{section([调查附记],slots.survey)}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{new();render-appendix(slots.appendix)}
  if "translation" in slots{section([外文文献翻译],slots.translation)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  notes
}
