#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {

  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let english-title=if g("title_en")!="" {g("title_en")} else {g("title-en")}
  let p(k)=if named { g(k) } else { "" }
  let s(k)=slots.at(k,default:[])
  let degree="硕士学位论文"
  let running=if g("degree_label")=="" {degree} else {g("degree_label")}
  let face=zh-serif+latin-serif
  let next()=pagebreak(weak:true)
  let lead=5.5pt
  let chapter-no=state("hynu.chapter",0)
  let num(n)={
    let k=chapter-no.get()
    if k>0 { numbering("1-1",k,n) } else { str(n) }
  }
  let field(label,val)=if val!="" { block(above:7pt,[#label：#val]) }
  let heading-style(t,sz:14pt)=align(center,text(font:zh-sans,size:sz,weight:"bold",t))
  let front-foot=context align(center,text(font:face,size:9pt,
    numbering("I",counter(page).get().first())))
  let body-foot=context align(center,text(font:face,size:9pt,str(counter(page).get().first())))
  let body-head=block(width:100%, {
    grid(columns:(36mm,1fr),gutter:4pt,
      align(left,text(size:10.5pt,running)),
      align(right,text(size:10.5pt,meta.title)))
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let front-label(t)={
    heading-style(t)
    v(17.5pt)
  }
  let toc-item(t)=heading(numbering:none,outlined:true,level:1)[#t]
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:32mm,top:37mm,bottom:31mm),numbering:none,
    header-ascent:11mm,footer-descent:12mm)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,
    first-line-indent:(amount:2em,all:true))
  show figure.caption: set text(font:zh-kai,size:10.5pt)
  show figure.caption: set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num)
  show figure.where(kind:image):set figure(supplement:[图],numbering:num)
  show table:set text(font:face,size:10.5pt)
  show table:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#num(n))],supplement:[式])
  show heading: set text(font:zh-sans,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:8.75pt,below:8.75pt)
  show heading.where(level:1):it=>align(center,text(size:14pt,it))
  show heading.where(level:1):set block(above:17pt,below:17pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:2):set block(above:12pt,below:12pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):set block(above:6pt,below:6pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:4):set block(above:6pt,below:6pt)
  let cover(inner:false)={
    set par(first-line-indent:0pt)
    if inner {
      grid(columns:(1fr,1fr),gutter:12pt,
        [学校代号：10546],if p("student_code")!="" {[学号：#p("student_code")]} else {[]},
        if g("classification")!="" {[分类号：#g("classification")]} else {[]},
        if g("secrecy")!="" {[密级：#g("secrecy")]} else {[]})
    }
    v(1fr)
    align(center,text(font:zh-sans,size:18pt,weight:"bold",if inner {[衡阳师范学院硕士学位论文]} else {[硕士学位论文]}))
    v(24pt)
    align(center,text(font:zh-sans,size:if inner {18pt} else {22pt},weight:"bold",meta.title))
    if inner and english-title!="" {
      v(9pt)
      align(center,par(justify:false,first-line-indent:0pt,text(font:latin-serif,size:18pt,weight:"bold",english-title)))
    }
    v(22pt)
    align(center,block(width:122mm,{
      set text(size:16pt)
      if names.len()>0 { field(if inner {"作者姓名"} else {"学位申请人姓名"},names.join("、")) }
      field("学科专业",p("discipline"))
      field(if inner {"学院（系）"} else {"培养单位"},p("college"))
      field(if inner {"指导教师"} else {"导师姓名及职称"},p("supervisor"))
      if inner {
        field("论文答辩日期",g("defense_date"))
        field("答辩委员会主席",p("committee_chair"))
      }
    }))
    v(1fr)
    align(center,text(size:15pt,[衡阳师范学院]))
    align(center,text(size:15pt,g("submit_date")))
  }
  if named and "cover" in slots { s("cover") } else { cover() }
  next()
  cover(inner:true)
  if named and "declaration" in slots {
    next()
    s("declaration")
  } else if named {
    next()
    align(center,text(font:zh-sans,size:15pt,weight:"bold",[原创性声明]))
    v(18pt)
    [本人声明，所呈交的学位论文,是本人在导师指导下进行研究工作所取得的成果。据我所知，除了论文中特别加以标注和致谢的地方外，论文中不包含任何他人已经发表或撰写过的研究成果。也不包含为获得衡阳师范学院或其他单位的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的贡献均已在论文中作了明确的说明。]
    v(28pt)
    align(right,[作者签名：　　　　　　 日期：　　年　　月　　日])
    v(36pt)
    align(center,text(font:zh-sans,size:15pt,weight:"bold",[学位论文授权使用声明]))
    v(18pt)
    [本人了解衡阳师范学院有关保留、使用学位论文的规定，即：学校有权保留学位论文并根据国家或湖南省有关部门规定送交学位论文，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以采用复印、索引或其他手段保存学位论文。同时可以将学位论文编入《中国学位论文全文数据库》，并通过网络向社会公众提供信息服务。本人提交的电子文档的内容和纸质论文的内容相一致。]
    v(26pt)
    align(right,[作者签名：　　　　　　　 导师签名：　　　　　　　　])
    align(right,[签字日期：　 年　月　日　　 签字日期：　 年　月　日])
  }
  next()
  set page(numbering:"I",number-align:center+bottom,footer:front-foot)
  counter(page).update(1)
  if "abstract" in slots {
    let fund=if named {g("funding")} else {""}
    {
      set page(footer:context {
        if fund!="" and counter(page).get().first()==1 {
          align(left,text(size:9pt,[本研究得到 #fund 资助。]))
        }
        front-foot
      })
      show heading.where(level:1):h=>align(center,text(font:zh-sans,size:16pt,weight:"bold",[摘　要]))
      heading(outlined:true,numbering:none,bookmarked:false)[中文摘要]
      set text(size:14pt)
      slots.abstract
      if meta.keywords_list.len()>0 {
        v(16pt)
        align(left,[#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")])
      }
      next()
    }
  }
  if "abstract-en" in slots {
    {
      show heading.where(level:1):h=>align(center,text(font:zh-sans,size:16pt,weight:"bold",[ABSTRACT]))
      heading(outlined:true,numbering:none,bookmarked:false)[英文摘要]
      set text(font:latin-serif,size:14pt)
      set par(first-line-indent:(amount:4em,all:true))
      s("abstract-en")
      if meta.keywords_en_list.len()>0 {
        v(15pt)
        align(left,[#text(font:zh-sans,weight:"bold",[KEY WORDS:]) #meta.keywords_en_list.join(", ")])
      }
    }
    next()
  }
  heading-style([目　　录],sz:16pt)
  v(25pt)
  {
    set par(first-line-indent:0pt)
    show outline.entry.where(level:1):set text(font:zh-sans,size:14pt,weight:"bold")
    show outline.entry.where(level:2):set text(font:face,size:14pt,weight:"bold")
    show outline.entry.where(level:3):set text(font:face,size:14pt,weight:"regular")
    outline(title:none,depth:3,indent:1em)
  }
  for (k,t) in (("symbols","符号、单位与术语说明"),("abbreviations","缩写说明")) {
    if k in slots {
      next()
      front-label(t)
      s(k)
    }
  }
  next()
  set page(header:body-head,numbering:"1",footer:body-foot)
  counter(page).update(1)
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 {[第#numbering("一",a.first())章]} else {numbering("1.1",..a)}
    })
    show heading.where(level:1):h=>{
      next()
      chapter-no.update(counter(heading).at(h.location()).first())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    slots.body
  }
  if slots.bibliography!=none {
    next()
    toc-item([参考文献])
    render-bib(slots.bibliography,leading:lead,entry-spacing:lead)
  }
  if "appendix" in slots {
    next()
    toc-item([附录])
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[附录 #numbering("A",ns.pos().first()) ]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1): h => {
      chapter-no.update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
    render-appendix(slots.appendix)
  }
  if named and "publications" in slots {
    next()
    toc-item([攻读学位期间的研究成果])
    v(35pt)
    s("publications")
  }
  if named and "acknowledgements" in slots {
    next()
    toc-item([致　谢])
    slots.acknowledgements
  }
  if named and "spine" in slots {
    next()
    set page(header:none,footer:none,numbering:none)
    s("spine")
  }
}
