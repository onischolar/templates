#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let author=names.join("、")
  let private(k)=if blind{""}else{g(k)}
  let step=8pt
  let next()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let section(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  let title-page(outer:false)={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    if not outer or g("preprinted_cover",d:false)==false{
      centerline(text(font:zh-serif,size:24pt,weight:"bold")[哈尔滨工业大学])
      v(12pt)
      centerline(text(font:zh-sans,size:22pt)[本科毕业设计（论文）])
    }
    v(45pt)
    centerline(text(font:zh-sans,size:22pt,meta.title))
    v(30pt)
    if author!=""{centerline(text(font:zh-serif,size:18pt,weight:"bold",author))}
    v(1fr)
    align(center,grid(columns:(auto,1fr,auto,1fr),column-gutter:6pt,row-gutter:14pt,align:(right,left,right,left),text(font:zh-sans)[院（系）：],g("college"),text(font:zh-sans)[专 业：],g("major"),text(font:zh-sans)[学　号：],private("student_id"),text(font:zh-sans)[指导教师：],private("supervisor")))
    v(30pt)
    if has(g("date")){centerline(strong(g("date")))}
    v(24pt)
  }
  let headline=block(width:100%,above:0pt,below:0pt,{
    centerline(text(size:9pt)[哈尔滨工业大学本科毕业设计（论文）])
    v(1pt)
    line(length:100%,stroke:0.8mm)
    v(1pt)
    line(length:100%,stroke:0.4pt)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:37mm,bottom:34mm),numbering:none,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,fill:black,lang:"zh",region:"CN")
  set par(first-line-indent:(amount:2em,all:true),leading:step,spacing:step,justify:true)
  show heading: set text(font:zh-sans,size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:step,below:step,sticky:true)
  show heading.where(level:1): set text(size:18pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(above:28pt,below:22pt,sticky:true)
  show heading.where(level:2): set text(size:15pt)
  show heading.where(level:2): set block(above:15pt,below:15pt)
  show heading.where(level:3): set text(size:14pt)
  show heading.where(level:3): set block(above:12pt,below:12pt)
  show figure.caption: set text(size:10.5pt,font:zh-serif)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure.caption(separator:h(.5em))
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show link:set text(fill:black)
  if not blind{title-page(outer:true);next();title-page();next()}
  set page(numbering:"I",number-align:bottom+center,header:headline,header-ascent:2mm,footer:auto,footer-descent:0.3mm)
  counter(page).update(1)
  let abs(en:false)={
    section(if en{[Abstract]}else{[摘 要]})
    if en{set text(font:latin-serif,lang:"en");s("abstract-en")}else{s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(step);block({set par(first-line-indent:0pt);strong(if en{[Keywords: ]}else{[关键词：]});kw.join(if en{", "}else{"；"})})}
  }
  if has(s("abstract")){abs();next()}
  if has(s("abstract-en")){abs(en:true);next()}
  if has(s("symbols")){section([物理量名称及符号表]);s("symbols");next()}
  section([目 录],listed:false)
  {
    show outline.entry.where(level:1):set text(font:zh-sans)
    show outline.entry:set text(size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:step,spacing:step,justify:false)
    show outline.entry: oni-app-outline
    outline(title:none,depth:int(g("toc_depth",d:"3")),indent:2em)
  }
  next()
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let partnum(..a)=if a.pos().len()==1{[第 #a.pos().first() 章 ]}else{numbering("1.1",..a.pos())}
  let render(c,app:false)={
    set heading(numbering:if app{(..a)=>if a.pos().len()==1{[附录 #numbering("A",a.pos().first()) ]}else{numbering("A.1",..a.pos())}}else{partnum})
    let num(n)=if app{numbering("A-1",counter(heading).get().first(),n)}else{[#counter(heading).get().first()-#n]}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:image):set figure(numbering:num,supplement:[图])
    show figure.where(kind:table):set figure(numbering:num,supplement:[表])
    show heading.where(level:1): it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if app and oni-is-bare-app(it.body) { oni-app-label(it, gap: 14pt) } else { it }
    }
    c
  }
  render(s("body"))
  if has(s("conclusion")){next();section([结论]);s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next();section([参考文献])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:step,entry-spacing:step,hanging-indent:2em)}else{s("bib_manual")}
  }
  if not blind and g("statement",d:true){
    next();section([原创性声明])
    [本人郑重声明：本毕业设计（论文）为本人在指导教师指导下独立完成的研究成果，除文中已经注明的引用内容外，不包含他人已经发表或撰写的成果。]
    v(36pt)
    align(right)[学生签名：#h(30mm) 日期：#h(20mm)]
  }
  if not blind and has(s("acknowledgements")){next();section([致谢]);s("acknowledgements")}
  if has(s("appendix")){
    next();counter(heading).update(0)
    let raw=s("appendix")
    let rr=if raw.has("children"){raw.children}else{(raw,)}
    if not rr.any(x=>x.func()==heading and x.depth==1){
      render([#heading(level:1,oni-bare-app-cn)#raw],app:true)
    }else{render(raw,app:true)}
  }
}
