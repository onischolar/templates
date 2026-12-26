#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let science=g("discipline")!="humanities"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(n=>n!="")}else{()}
  let private(k)=if named{g(k)}else{""}
  let title=g("title")
  let paper=(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm))
  let continued=if science{none}else{(page,last)=>if page==0{none}else{
    context {
      let prior=query(selector(figure.where(kind:table)).before(here()))
      if prior.len()>0{
        let t=prior.last()
        block(width:100%,align(right,[续表#numbering(t.numbering,..t.counter.at(t.location()))]))
      }
    }
  }}
  show: oni-academic-defaults.with(continued:continued)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    if p.above{
      block(sticky:true,p.captions)
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  set document(title:title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let centered(c,fs:16pt,face:zh-sans,bold:false,below:0pt)=block(width:100%,sticky:true,below:below,{
    set text(font:face,size:fs,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:fs/4,spacing:0pt,justify:false)
    align(center,c)
  })
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let field(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(left,[#x]))
  leaf({
    v(8mm)
    centered([青岛科技大学],fs:30pt)
    v(15mm)
    centered(if science{[本科毕业设计（论文）]}else{[本科毕业论文（设计）]},fs:26pt)
    v(18mm)
    set text(font:zh-sans,size:16pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    grid(columns:(34mm,1fr),row-gutter:13pt,column-gutter:4mm,align:left+top,
      [论文题目：],field(title),
      [学生姓名：],field(names.join("、")),
      [学生学号：],field(private("student_id")),
      [学院（校区）：],field(g("department")),
      [专　　业：],field(g("major")),
      [班　　级：],field(private("class_name")),
      [指导教师：],field(private("supervisor")),
      [辅导教师：],field(private("co_supervisor")),
      [完成日期：],field(g("date")))
    v(1fr)
  })
  let footer(style)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(style)))
  let header(c)=block(width:100%,stroke:(bottom:1pt),inset:(bottom:3pt),{
    set text(size:9pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(center,c)
  })
  let roman="I"
  counter(page).update(1)
  if has("abstract"){
    set page(..paper,header:header([中文摘要]),header-ascent:10mm,footer:footer(roman),footer-descent:10mm,numbering:none)
    pad(x:15mm,centered(title,fs:16pt))
    v(20pt)
    centered([摘　要],fs:16pt,below:20pt)
    s("abstract")
    if meta.keywords_list.len()>0{
      block(above:15pt,{
        set par(first-line-indent:0pt)
        [#text(font:zh-sans,size:14pt)[关键词：]#meta.keywords_list.join("；")]
      })
    }
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    set page(..paper,header:header(text(font:latin-serif)[ABSTRACT]),header-ascent:10mm,footer:footer(roman),footer-descent:10mm,numbering:none)
    if g("title_en")!=""{
      pad(x:15mm,centered(upper(g("title_en")),fs:16pt,face:latin-serif,bold:true))
      v(60pt)
    }
    centered([ABSTRACT],fs:16pt,face:latin-serif,bold:true,below:40pt)
    {
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        block(above:30pt,{
          set par(first-line-indent:0pt)
          [#text(weight:"bold",size:14pt)[KEY WORDS: ]#meta.keywords_en_list.join("; ")]
        })
      }
    }
    pagebreak(weak:true)
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let headings=nodes(slots.body).any(x=>x.func()==heading)
  set heading(numbering:(..p)=>if p.pos().len()<=4{numbering("1.1",..p.pos())}else if p.pos().len()==5{numbering("(1)",p.pos().last())}else{numbering("a",p.pos().last())})
  if headings{
    set page(..paper,header:header([目　录]),header-ascent:10mm,footer:footer(roman),footer-descent:10mm,numbering:none)
    centered([目　录],fs:16pt,below:40pt)
    {
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:4,indent:1em)
    }
    pagebreak(weak:true)
  }
  counter(page).update(1)
  set page(..paper,numbering:none,header:context header(if calc.odd(counter(page).get().first()){
    if science{[青岛科技大学本科毕业设计（论文）]}else{[青岛科技大学本科毕业论文（设计）]}
  }else{title}),header-ascent:10mm,footer:footer("1"),footer-descent:10mm)
  let chapter-number(n)=numbering("1-1",calc.max(1,counter(heading).get().first()),n)
  set figure(numbering:if science{chapter-number}else{"1"},gap:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:zh-serif,size:12pt,weight:"bold")
    it
  }
  set table(inset:5pt,align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:if science{n=>[(#chapter-number(n))]}else{"(1)"},supplement:[式])
  show heading.where(level:1):set heading(supplement:[章])
  show heading:it=>{
    let l=it.level
    let fs=(16pt,14pt,12pt).at(l - 1,default:12pt)
    let lead=fs/4
    let space=if l==1{0pt}else if l==2 or l==3 or (l==4 and science){lead + 7.5pt}else{lead}
    if l==1 and it.numbering!=none{
      pagebreak(weak:true)
      if science{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    set text(font:zh-sans,size:fs,weight:"regular")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    block(width:100%,above:space,below:if l==1{20pt}else{space},sticky:true,
      if l==1{align(center,it)}else if l>=5{pad(left:24pt,it)}else{it})
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if has("bibliography") or has("bib_manual"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{
        if has("bib_manual"){s("bib_manual")}
        set text(size:10.5pt)
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:10.5pt/4,entry-spacing:10.5pt/4)
      }else if has("bibliography"){
        render-bib(s("bibliography"),size:10.5pt,leading:10.5pt/4,entry-spacing:10.5pt/4)
      }else if has("bib_manual"){s("bib_manual")}
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>numbering("A-1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A-1",calc.max(1,counter(heading).get().first()),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("acknowledgements") and named{
    pagebreak(weak:true)
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
}
