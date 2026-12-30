#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let d=if g("design")==true{"毕业设计"}else{"毕业论文"}
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:face,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,justify:false,leading:4pt);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(body)=page(..base,header:none,footer:none,numbering:none,body)
  let pdf(k)=oni-embed-pdf-pages(p(k),pages:(1,))
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch(c)=c.func()==heading and c.depth==1
  let xs=node(slots.body)
  let hno(..a)={
    let n=a.pos()
    let depth=n.len()
    let i=n.last()
    let cn=numbering("一",i)
    let t=g("heading_scheme")
    if t==2{([#cn、],[（#cn）],[#i.],[（#i）]).at(depth - 1,default:numbering("1.1",..n))}
    else if t==3{([第#cn 章],[#cn、],[（#cn）],[#i.]).at(depth - 1,default:numbering("1.1",..n))}
    else if t==4{([第#cn 章],[第#cn 节],[#cn、],[（#cn）]).at(depth - 1,default:numbering("1.1",..n))}
    else if t==5{([第#cn 篇],[第#cn 章],[第#cn 节],[#cn、]).at(depth - 1,default:numbering("1.1",..n))}
    else{numbering("1.1",..n)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,first-line-indent:(amount:2em,all:true),spacing:0pt,justify:true)
  show text.where(lang:"en"):set text(font:latin-serif)
  set heading(numbering:hno)
  show heading:hd=>{
    let l=hd.level
    let fol=hd.numbering
    let x=if fol==none{hd.body}else{context [#counter(heading).display(fol)#h(1em)#hd.body]}
    let n=(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    block(width:100%,sticky:true,above:if l==1{7pt}else{4pt},below:if l==1{15pt}else{1.5pt},
      if fol==none{centered(x,n:if hd.body==[参考文献]{14pt}else{n},w:"regular")}
      else{fmt(x,n:n,f:if l>=4{zh-sans}else{face})})
  }
  let sec(t)=heading(t,numbering:none)
  let signed(c)=[#c#h(2mm)#box(width:27mm,line(length:100%,stroke:.45pt))]
  let field(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),centered(c,n:12pt,w:"regular"))
  let row(k,c)=(fmt(k,n:12pt),field(c))
  if p("cover_pdf")!=""{pdf("cover_pdf")}
  else if not blind{leaf({
    v(28mm);align(center,image("nefu-wordmark.jpg",width:79mm))
    v(14mm)
    centered(if d=="毕业论文"{[毕　业　论　文]}else{[毕　业　设　计]},n:26pt,f:zh-sans)
    v(22mm)
    centered(meta.title,n:20pt,f:zh-kai,w:"regular")
    if g("subtitle")!=""{v(2pt);centered([——#g("subtitle")],n:16pt,f:zh-kai,w:"regular")}
    v(16mm)
    align(center,block(width:110mm,grid(columns:(34mm,1fr),row-gutter:4pt,align:(left+horizon,center+horizon),
      ..row([学生姓名：],authors.join("　")),..row([专业班级：],p("student_class")),..row([指导教师：],p("advisor")),..row([学　　院：],g("college")))))
    if p("date")!=""{v(12mm);centered(p("date"),n:12pt,w:"regular")}
  })}
  if p("task_pdf")!=""{pdf("task_pdf")}
  else if not blind and p("task_details")!=""{leaf({
    centered([#d 任务书],n:18pt,f:zh-sans);v(12mm)
    grid(columns:(32mm,1fr),row-gutter:7pt,align:(left+horizon,center+horizon),
      ..row([题　　目：],meta.title),..row([学生姓名：],authors.join("　")),..row([专业班级：],p("student_class")),
      ..row([指导教师：],p("advisor")))
    v(11mm);block({set par(first-line-indent:0pt);[任务、工作量及计划：]})
    v(6pt);p("task_details")
    v(15mm);grid(columns:(1fr,1fr),column-gutter:7mm,align:center+horizon,signed([指导教师签字：]),signed([专业负责人签字：]))
    v(8mm);align(right,[年　　　月　　　日])
  })}
  let front-mark(t)=heading(t,numbering:none,supplement:[nefu-preliminary])
  show heading.where(supplement:[nefu-preliminary]):it=>box(width:0pt,height:0pt)
  set page(..base,header:none,footer:none,numbering:none)
  set par(leading:3pt,first-line-indent:(amount:2em,all:true),spacing:3pt,justify:true)
  if "abstract" in slots{
    front-mark([摘要])
    centered(meta.title,n:18pt,f:zh-sans)
    if g("subtitle")!=""{centered([——#g("subtitle")],n:14pt,f:zh-sans)}
    v(14pt);centered([摘要],n:16pt,f:zh-sans,w:"regular");v(9pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong([关键词])：#meta.keywords_list.join("；")]})}
    new()
  }
  if "abstract-en" in slots{
    front-mark([Abstract])
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{centered(g("title_en"),n:18pt,f:latin-serif)}
    v(14pt);centered([Abstract],n:16pt,f:latin-serif);v(9pt)
    set par(leading:6pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong([Keywords]): #meta.keywords_en_list.join("; ")]})}
    new()
  }
  let main-anchor=<nefu-body>
  let tail-anchor=<nefu-tail>
  let bodypos(pos)={
    let a=query(main-anchor).at(0,default:none)
    let b=query(tail-anchor).at(0,default:none)
    a!=none and pos.page()>=a.location().page() and (b==none or pos.page() < b.location().page())
  }
  if xs.any(ch){
    centered([目录],n:16pt,f:zh-sans);v(9pt)
    show outline.entry:it=>{
      let loc=it.element.location()
      let tagged=it.element.supplement==[nefu-preliminary]
      let x=if it.level==1{strong(it.body())}else{it.body()}
      link(loc,it.indented(it.prefix(),[
        #x#context if not tagged and bodypos(loc){[#h(.25em)#box(width:1fr,it.fill)#h(.25em)#numbering("1",..counter(page).at(loc))]}
      ]))
    }
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    outline(title:none,depth:3,indent:1.5em)
    new()
  }
  if g("symbols")!=""{
    front-mark([主要符号表]);centered([主要符号表])
    for s in g("symbols").split("\n"){par(s)}
    new()
  }
  let selector(k)=figure.where(kind:k)
  let list-of(k,t)=context if query(selector(k)).len()>0{
    centered(t)
    show outline.entry:it=>{
      let loc=it.element.location()
      link(loc,it.indented(it.prefix(),[#it.body()#context if bodypos(loc){[#h(.25em)#box(width:1fr,it.fill)#h(.25em)#numbering("1",..counter(page).at(loc))]}]))
    }
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    outline(title:none,target:selector(k))
    new()
  }
  if g("illustration_lists")==true{list-of(image,[图清单]);list-of(table,[表清单])}
  let hdr=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:1.4pt),
    centered([东北林业大学毕业设计（论文）],n:9pt,f:zh-serif,w:"regular"))
  let folio=context centered(counter(page).display("1"),n:9pt,f:latin-serif,w:"regular")
  set page(..base,header:hdr,header-ascent:7mm,footer:folio,footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)#main-anchor]
  if p("project_source")!=""{footnote(p("project_source"))}
  set figure(gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:89%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.where(kind:table):fg=>context{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          block(width:100%,inset:(bottom:5pt),centered([表 #numbering(fg.numbering,..counter(selector(table)).at(fg.location()))（续）],n:10.5pt,w:"regular"))
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.6pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    fg
  }
  let marks(s)=s.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
  let chapter(s,prefix)={
    for k in (image,table){counter(selector(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"-"+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    for x in s{
      if ch(x) and x.body==[结论]{
        let v=sec(x.body);let target=x.at("label",default:none)
        if target==none{v}else{[#v#target]}
      }else{x}
    }
  }
  let ix=marks(xs)
  if ix.len()==0{chapter(xs,"1")}
  else{
    for x in xs.slice(0,ix.first()){x}
    for (j,i) in ix.enumerate(){
      if j>0{new()}
      chapter(xs.slice(i,ix.at(j + 1,default:xs.len())),str(j + 1))
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:0pt)
  }
  if "appendix" in slots or "acknowledgements" in slots{
    new()
    set page(..base,header:none,footer:none,numbering:none)
    [#metadata(none)#tail-anchor]
    if "appendix" in slots{
      let s=node(slots.appendix);let i=marks(s)
      if i.len()==0{sec([附录A]);chapter(s,"A")}
      else{
        for (j,k) in i.enumerate(){
          if j>0{new()}
          let n=numbering("A",j + 1)
          let prefix=if j==0{s.slice(0,k)}else{()};if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};labelled-heading(s.at(k),heading([附录#n#h(1em)#text(size:0pt)[ ]#s.at(k).body],numbering:none));chapter(prefix+s.slice(k + 1,i.at(j + 1,default:s.len())),n)
        }
      }
    }
    if not blind and "acknowledgements" in slots{new();sec([致谢]);slots.acknowledgements}
  }
  let report(t,k,label)=if p(k)!=""{new();pdf(k)}
    else if not blind and p("task_details")!=""{new();leaf({
      centered(t,n:16pt,f:zh-sans);v(9pt)
      grid(columns:(34mm,1fr),row-gutter:4pt,align:(left+horizon,center+horizon),
        ..row([#d 题目],meta.title),..row([学生姓名],authors.join("　")),..row([专业班级],p("student_class")))
      v(9pt)
      block(width:100%,height:95mm,stroke:.5pt,inset:7pt,label)
      v(8pt);align(left,signed([建议成绩：]))
      v(8pt);align(right,[#signed([签字：])　年　　　月　　　日])
    })}
  report([#d 评审意见表 A],"review_a_pdf",[指导教师评语：])
  report([#d 评审意见表 B],"review_b_pdf",[评阅人评语：])
  report([#d 答辩委员会意见],"review_c_pdf",[答辩委员会意见：])
}
