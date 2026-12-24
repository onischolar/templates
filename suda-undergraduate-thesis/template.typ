#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let hum=g("humanities")==true
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:33mm,bottom:27mm))
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let named(k)=if blind{""}else{g(k)}
  let new()=pagebreak(weak:true)
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(..xs)={
    let a=xs.pos()
    if hum{
      if a.len()==1{[第#numbering("一",a.first())章]}
      else if a.len()==2{[第#numbering("一",a.last())节]}
      else if a.len()==3{[#numbering("一",a.last())、]}else{[(#numbering("一",a.last()))]}
    }else{
      if a.len()==1{[第 #a.first() 章]}else if a.len()==2{[第 #numbering("1.1",..a) 节]}else{numbering("1.1",..a)}
    }
  }
  let c(body,n:15pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#body],font:f,size:n,weight:w)
  })
  let cen(body,n:12pt)=c(body,n:n,f:face,w:"regular")
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let phase(loc)={
    let v=query(<suda-ug-body>).at(0,default:none)
    if v!=none and loc.page()>=v.location().page(){"1"}else{"i"}
  }
  let folio=context {
    let f=phase(here())
    c(if f=="1"{[-#counter(page).display(f)-]}else{counter(page).display(f)},n:9pt,f:face,w:"regular")
  }
  let head={set par(spacing:0pt);c([苏州大学本科生毕业设计（论文）],n:9pt,f:face,w:"regular");v(3pt);line(length:100%,stroke:.5pt)}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if g("cover_pdf")!="" and not blind{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,justify:false)
    if not blind{align(center,image("suda-cover-name.png",width:82mm))}
    v(.5fr);c([本 科 毕 业 设 计（论 文）],n:30pt);v(1fr)
    let field(x)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.5pt),cen(x,n:14pt))
    align(center,grid(columns:(27mm,35mm,15mm,34mm),align:left+horizon,row-gutter:9pt,column-gutter:4pt,
      [学院(部)],grid.cell(colspan:3,field(named("school"))),
      [题　目],grid.cell(colspan:3,field(if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]})),
      [年　级],field(g("grade")),[专业],field(g("major")),
      [班　级],field(named("cohort")),[学号],field(named("student_id")),
      [姓　名],grid.cell(colspan:3,field(ns.join("、"))),
      [指导老师],field(named("advisor")),[职称],field(named("advisor_title")),
      [论文提交日期],grid.cell(colspan:3,field(named("date")))))
    v(1fr)
  })}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,2))}
    else{
      leaf({
        c([苏州大学]);c([本科毕业设计（论文）独创性声明]);v(16pt)
        [本人郑重声明：所提交的本科毕业设计（论文）是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本设计（论文）不含其他个人或集体已经发表或撰写过的研究成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人承担本声明的法律责任。]
        v(20pt);[作者签名：　　　　　　　　　日　期：]
      })
      leaf({
        c([苏州大学]);c([本科毕业设计（论文）使用授权声明]);v(16pt)
        [本人完全了解苏州大学关于收集、保存和使用本科毕业设计（论文）的规定，即：本科毕业设计（论文）的著作权以及文中研究成果的知识产权归属苏州大学。苏州大学有权向国家有关部门或第三方机构送交毕业设计（论文）的复印件和电子文档，允许毕业设计（论文）被查阅和借阅，可以采用影印、缩印或其他复制手段保存和汇编毕业设计（论文），可以将毕业设计（论文）的全部或部分内容编入有关数据库进行检索。 ]
        v(14pt);[本设计（论文）属　涉密设计（论文）□　 在 #g("restricted_year") 年 #g("restricted_month") 月解密后适用本规定。]
        par([　　　　　　　　　非涉密设计（论文）□])
        v(18pt);[论文作者签名：　　　　　　　　日　期：]
        par([导师签名：　　　　　　　　　　日　期：])
      })
    }
  }
  set heading(numbering:chapter)
  show heading: h=>{
    let n=h.level
    set text(font:sans,weight:"bold",size:if n<=2{15pt}else{12pt})
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if n==1{center}else{left},block(above:0pt,below:18pt,sticky:true,h))
  }
  let section(t,b,listed:true)={new();heading(t,numbering:none,outlined:listed);b}
  let body=nodes(slots.body)
  let kw(t,x,sep)=if x.len()>0{v(12pt);strong(t);x.join(sep)}
  set page(..sheet,header:none,footer:folio,footer-descent:3.83mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    c(meta.title,n:18pt);v(14pt);c([摘　要],n:15pt);v(10pt)
    slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();set text(lang:"en",font:latin-serif)
    c(g("title_en"),n:18pt,f:latin-serif);v(14pt);c([Abstract],n:15pt,f:latin-serif);v(10pt)
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:14pt,font:if it.level==1{sans}else{face})#h(.3em)
      #box(width:1fr,it.fill)#h(.3em)#context numbering(phase(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    set text(size:14pt)
    section([目　录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  new();set page(header:head,header-ascent:7mm)
  counter(page).update(1);[#metadata(none)<suda-ug-body>]
  counter(heading).update(0)
  show figure.where(kind:image):set block(inset:(bottom:32pt))
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:i=>context{
    let ns=query(footnote)
    let x=ns.at(i - 1,default:none)
    str(if x==none{1}else{ns.slice(0,i).filter(n=>n.location().page()==x.location().page()).len()})
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt))
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{series((heading([]),)+xs,appendix:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  for (key,title) in (("assignment",[任务书]),("translation",[外文文献资料及中文译稿]),("literature-review",[文献综述]),
    ("reading-report",[读书报告]),("midterm",[中期检查表]),("defense-record",[答辩记录表]),
    ("grading",[成绩评定表]),("detection-report",[检测报告])){
    if key in slots and (not blind or key in ("translation","literature-review","reading-report")){
      leaf({c(title);v(12pt);slots.at(key)})
    }
  }
}
