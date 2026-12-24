#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:25mm)
  let inner=(paper:"a4",margin:(top:21mm,bottom:25mm,x:25mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let folio-style(loc)={
    let m=query(<nuist-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(folio-style(here())),n:9pt,font:latin-serif)
  let leaf(c)=page(..cover-sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);c})
  let fields(rows,n:14pt,f:face,gap:7pt,label-width:7)={
    set text(font:f,size:n)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(label-width*n,1fr),row-gutter:gap,column-gutter:3pt,
      ..rows.map(((a,b))=>([#a：],[#b])).flatten())
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:i=>[#i〕])
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let kai=zh-kai
  let degree=if g("project")==true{"本科毕业设计"}else{"本科毕业论文"}
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    [单位代码：10300]
    v(.55fr)
    if not blind{align(center,image("wordmark.png",width:95mm))}
    v(.55fr);cen([继续教育学院],n:26pt,font:sans,w:"bold")
    v(16pt);cen(degree,n:21pt,font:sans,w:"bold")
    v(.5fr)
    if not blind{align(center,image("emblem.png",width:40mm))}
    v(.4fr)
    cen(meta.title,n:18pt,font:sans,w:"bold")
    if g("title_en")!=""{v(5pt);cen(g("title_en"),n:16pt,font:latin-serif,w:"bold")}
    v(.45fr)
    fields((("学生姓名",names.join("、")),("学　号",private("student_id")),("专　业",g("major")),
      ("教学点",private("teaching_site")),("指导教师",private("advisor"))),n:15pt,gap:5pt)
    v(.7fr);cen(g("date"),n:15pt)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([郑　重　声　明],n:16pt,font:sans,w:"bold");v(16pt)
      [本人以“求实 创新”的科学精神从事科学研究工作，所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。本论文尽我所知，所有测试、数据和相关材料均真实有效；文中除引文和致谢内容外，未抄袭其他人或其他机构已经发表或撰写过的研究成果。与我一同工作同志对本研究所做的贡献均已在论文中作了声明并表示谢意。]
      [本人毕业论文及涉及相关资料若有不实，愿意承担一切相关的法律责任。]
      v(14pt);[论文作者签名：　　　　　　　签字日期：]
      v(28pt);cen([论文使用授权说明],n:16pt,font:sans,w:"bold");v(15pt)
      [本人授权南京信息工程大学可以保留并向国家有关部门或机构送交论文和电子文档；允许论文被查阅和借阅；可以将学位论文的全部或部分内容编入有关数据库进行检索；可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文。不可用于任何非法用途。论文的公布（包括刊登）授权南京信息工程大学办理。]
      v(14pt);[论文作者签名：　　　　　　　签字日期：]
      v(8pt);[指导教师签名：　　　　　　　签字日期：]
    })}
  }
  let ch(..xs)={
    let p=xs.pos()
    if g("social")==true{
      let k=p.at(-1,default:1)
      if p.len()==1{[第#numbering("一",k)章]}
      else if p.len()==2{[第#numbering("一",k)节]}
      else{numbering(("一、","（一）","1.").at(p.len() - 3,default:"1."),k)}
    }else{numbering("1.1",..p)}
  }
  set heading(numbering:ch)
  show heading:it=>{
    let l=it.level
    set text(font:if l<=2{sans}else{face},size:if l==1{14pt}else{12pt},weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    block(above:if l==1{14.4pt}else{9pt},below:9pt,sticky:true,it)
  }
  let word(t,b,f)=block({
    set par(first-line-indent:0pt)
    [#text(t,font:sans,weight:"bold")#text(b,font:f)]
  })
  let sec(t,c,centered:false)={new();if centered{
    show heading:it=>align(center,it)
    heading(t,numbering:none)
  }else{heading(t,numbering:none)};c}
  let body=nodes(slots.body)
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1{sans}else{face},size:if it.level==1{14pt}else{12pt})
    #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(folio-style(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:none,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    cen(meta.title,n:16pt,font:sans,w:"bold");v(10.5pt)
    if not blind{cen(names.join("、"),n:14pt);cen([南京信息工程大学继续教育学院，江苏 南京 210044],n:10.5pt);v(10.5pt)}
    word([摘　要：],slots.abstract,kai)
    if meta.keywords_list.len()>0{word([关键词：],meta.keywords_list.join("；"),kai)}
    new()
  }
  if "abstract-en" in slots{
    cen(g("title_en"),font:latin-serif,n:16pt,w:"bold");v(10.5pt)
    if not blind{
      cen(private("author_en"),n:14pt,font:latin-serif)
      cen([Continuing Education College, NUIST, Nanjing 210044, China],n:10.5pt,font:latin-serif);v(10.5pt)
    }
    word([Abstract: ],slots.at("abstract-en"),latin-serif)
    if meta.keywords_en_list.len()>0{word([Key Words: ],meta.keywords_en_list.join("; "),latin-serif)}
    new()
  }
  if body.any(root){cen([目　　　录],n:16pt,font:sans,w:"bold");v(10.5pt);outline(title:none,depth:3,indent:2em);new()}
  set page(..inner,header:cen([南京信息工程大学本科毕业论文（设计）],n:9pt),
    header-ascent:8mm,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<nuist-main>]
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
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
          align(right,text([续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt));v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(xs,app:false)={
    let n=0
    let chapter=g("chapter_numbers")==true
    for x in xs{
      if root(x){
        n+=1
        if app or chapter{reset()}
        if app{
          new()
          let h=heading([附录#numbering("A",n)　#x.body],numbering:none)
          let l=x.at("label",default:none)
          if l==none{h}else{[#h#l]}
        }else{x}
      }else{
        let k=calc.max(n,1)
        set heading(numbering:if app{(..seq)=>[附#numbering("A1.1",k,..seq.pos().slice(1))]}else{ch})
        set figure(numbering:if app{i=>numbering("A1",k,i)}else if chapter{i=>numbering("1-1",k,i)}else{"1"})
        set math.equation(numbering:if app{i=>[(#numbering("A1",k,i))]}else if chapter{i=>[(#numbering("1-1",k,i))]}else{"(1)"})
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:12pt,entry-spacing:0pt,leading:6pt))
  }
  if not blind and "acknowledgements" in slots{
    sec([致　　　谢],text(slots.acknowledgements,font:kai),centered:true)
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    set text(font:kai)
    show heading.where(level:1):set align(center)
    let k=xs.position(root)
    if k==none{series((heading(depth:1,[]),)+xs,app:true)}
    else{
      let prefix=xs.slice(0,k)

      series((xs.at(k),)+prefix+xs.slice(k+1),app:true)
    }
  }
}
