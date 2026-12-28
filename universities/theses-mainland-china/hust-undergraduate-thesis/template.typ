#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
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
  let english=false
  let human=false
  let design=false
  let step=10pt
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let plain(c)=block(width:100%,above:0pt,below:0pt,c)
  let next()=pagebreak(weak:true)
  let fixed-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  let cover-row(label,value)=(
    align(right,text(font:zh-serif,label)),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center,value))
  )
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:31.75mm,right:31.75mm,top:32.5mm,bottom:27mm),numbering:none,header:none,footer:none)
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt,fill:black,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"CN"})
  set par(first-line-indent:(amount:2em,all:true),leading:step,spacing:step,justify:true)
  set footnote(numbering:"1")
  show heading: set text(font:if english{latin-serif}else{zh-sans},weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:step,spacing:step)
  show heading: set block(above:step+4pt,below:step,sticky:true)
  show heading.where(level:1): set text(size:18pt)
  show heading.where(level:1): set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:3): set text(size:12pt)
  show heading.where(level:4): set text(size:12pt)
  show heading.where(level:1,numbering:none): set align(center)
  show figure.caption: set text(size:10.5pt,font:if english{latin-serif}else{zh-serif})
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure.caption(separator:h(.5em))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show link:set text(fill:black)
  let cover()={
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
    set text(font:zh-serif,size:15pt,lang:"zh")
    v(1mm)
    centerline(text(font:zh-sans,size:30pt,weight:"bold")[华中科技大学])
    v(15mm)
    centerline(text(font:zh-serif,size:32pt,weight:"bold")[本科生毕业设计（论文）])
    v(20mm)
    centerline(text(font:zh-sans,size:22pt,weight:"bold",meta.title))
    v(1fr)
    align(center,block(width:106mm,grid(columns:(34mm,1fr),row-gutter:24pt,column-gutter:8pt,align:(right,left),
      ..cover-row([院　系],g("college")),
      ..cover-row([专业班级],g("major")),
      ..cover-row([姓　名],author),
      ..cover-row([学　号],private("student_id")),
      ..cover-row([指导教师],private("supervisor"))
    )))
    v(1fr)
    if has(g("date")){centerline(g("date"))}
    v(15mm)
  }
  cover()
  next()
  if not blind and g("statement",d:true){
    set par(first-line-indent:(amount:2em,all:true),justify:true,leading:step,spacing:step)
    centerline(text(font:zh-sans,size:18pt,weight:"bold")[学位论文原创性声明])
    v(12pt)
    [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包括任何其他个人或集体已经发表或撰写的成果作品。本人完全意识到本声明的法律后果由本人承担。]
    v(30pt)
    align(right)[作者签名：#h(28mm) 日期：#h(20mm)]
    v(30pt)
    centerline(text(font:zh-sans,size:18pt,weight:"bold")[学位论文版权使用授权书])
    v(12pt)
    [本学位论文作者完全了解学校有关保障、使用学位论文的规定，同意学校保留并向有关学位论文管理部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权省级优秀学士论文评选机构将本学位论文的全部或部分内容编入有关数据进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
    parbreak()
    [本学位论文属于：□ 保密，在　　　年解密后适用本授权书；□ 不保密。]
    v(30pt)
    align(right)[作者签名：#h(28mm) 日期：#h(20mm)]
    v(26pt)
    align(right)[导师签名：#h(28mm) 日期：#h(20mm)]
    next()
  }
  let head= context block(width:100%,above:0pt,below:0pt,{
    centerline(text(font:zh-serif,size:10.5pt,"华中科技大学毕业设计（论文）"))
    v(3pt)
    line(length:100%,stroke:.5pt)
  })
  set page(numbering:"I",number-align:bottom+center,header:head,header-ascent:7mm,footer:auto,footer-descent:6mm)
  counter(page).update(1)
  let abs(en:false)={
    
    fixed-title(if en{[ABSTRACT]}else{[摘 要]})
    if en{set text(font:latin-serif,lang:"en");s("abstract-en")}else{set text(font:zh-serif,lang:"zh");s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(step);block({set par(first-line-indent:0pt);strong(if en{[Key Words: ]}else{[关键词：]});kw.join(if en{"; "}else{"；"})})}
  }
  if has(s("abstract")){abs();next()}
  if has(s("abstract-en")){abs(en:true);next()}
  if has(s("body")) or has(s("appendix")){
  fixed-title(if english{[TABLE OF CONTENTS]}else{[目 录]},listed:false)
  {
    show outline.entry:set text(size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:step,spacing:step,justify:false)
    show outline.entry: oni-app-outline
    outline(title:none,depth:3,indent:2em)
  }
  next()
  }
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let chapter-number(..a)=numbering("1.1",..a.pos())
  let app-number(..a)={
    let n=a.pos()
    if n.len()==1{if english{[Appendix #numbering("A",n.first())]}else{[附录 #numbering("A",n.first())]}}
    else{numbering("A.1",..n)}
  }
  let section-content(c,app:false)={
    set heading(numbering:if app{app-number}else{chapter-number})
    let n(p)=if app{[#numbering("A",counter(heading).get().first())#"-"#p]}else{[#counter(heading).get().first()#"-"#p]}
    set math.equation(numbering:p=>[(#n(p))])
    show figure.where(kind:image):set figure(numbering:n,supplement:if english{[Figure]}else{[图]})
    show figure.where(kind:table):set figure(numbering:n,supplement:if english{[Table]}else{[表]})
    show heading.where(level:1): it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set align(if true{center}else{left})
      if app and oni-is-bare-app(it.body) { oni-app-label(it, gap: 2pt) } else { it }
    }
    c
  }
  section-content(s("body"))
  let end(k,t,showit:true)={if showit and has(s(k)){next();fixed-title(t);s(k)}}
  end("conclusion",if english{[Conclusion]}else{[结论]})
  end("acknowledgements",[致谢],showit:not blind)
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    fixed-title(if english{[References]}else{[参考文献]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:step,entry-spacing:step,hanging-indent:2em)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if children.any(x=>x.func()==heading and x.depth==1){section-content(a,app:true)}
    else{section-content([#heading(level:1,if english {oni-bare-app-en} else {oni-bare-app-cn}) #a],app:true)}
  }
  end("publications",[大学期间发表或提交的论文],showit:not blind)
}
