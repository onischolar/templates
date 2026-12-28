#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(x=>x.name)}
  let person=authors.first(default:"")
  let private(k)=if blind{""}else{get(k)}
  let deg=get("degree",d:"master")
  let degree=if deg=="doctoral"{[博 士 学 位 论 文]}else if deg=="professional"{[专业硕士学位论文]}else if deg=="equivalent"{[同等学力硕士学位论文]}else{[硕 士 学 位 论 文]}
  let sec=get("security",d:"public")
  let security=if sec=="restricted"{"限制（5年）"}else if sec=="secret"{"秘密（10年）"}else if sec=="top"{"绝密（30年）"}else{""}
  let next()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let section(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
  let lead=8pt
  let appendix-mode=state("muc-appendix-mode",false)
  let horizontal=if get("print_duplex",d:false){(inside:27mm,outside:22mm)}else{(left:27mm,right:22mm)}
  set document(title:meta.title,author:if person!=""{(person,)}else{()})
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,..horizontal),numbering:none,header:none,footer:none)
  set text(font:zh-serif,size:12pt,fill:black,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:18pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:32pt,below:32pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set align(center)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show link:set text(fill:black)
  // Independent cover layout, with the original isolated emblem artwork from the school specification.
  if not blind{
    {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
      align(right,grid(columns:(auto,auto),align:(right,left),row-gutter:6pt,[学校代码：],[10052],[学 号：],get("student_id"),[密 级：],security))
      centerline(image("assets/cover-emblem.jpg",width:128mm,alt:"中央民族大学校名及校徽"))
      v(23pt)
      centerline(text(font:zh-serif,size:36pt,weight:"bold",degree))
      v(42pt)
      centerline(text(font:zh-kai,size:26pt,meta.title))
      v(1fr)
      align(center,block(width:85%,grid(columns:(auto,1fr),align:(right,left),column-gutter:10pt,row-gutter:12pt,
        text(size:16pt)[姓　　名：],text(size:16pt,person),
        text(size:16pt)[指导教师：],text(size:16pt,get("supervisor")),
        ..if has(get("co_supervisor")){(text(size:16pt)[副指导教师：],text(size:16pt,get("co_supervisor")))}else{()},
        text(size:16pt)[学　　院：],text(size:16pt,get("college")),
        text(size:16pt)[专　　业：],text(size:16pt,get("major")),
        text(size:16pt)[完成日期：],text(size:16pt,get("date")))))
      v(20pt)
    }
    next()
  }
  set page(numbering:"I",number-align:bottom+center,footer:auto)
  counter(page).update(1)
  if not blind{
    section([学位论文原创性声明],listed:false)
    [本人郑重声明：所呈交的学位论文，是本人在导师指导下进行研究工作所取得的研究成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
    v(28pt)
    align(right)[学位论文作者签字：#h(35mm)]
    align(right)[年　　月　　日]
    next()
    section([学位论文使用授权书],listed:false)
    [根据相关规定，我校的博士、硕士学位获得者均须向中央民族大学提交本人的学位论文纸质本及相应电子版。本人完全了解并同意中央民族大学拥有在《著作权法》规定范围内的学位论文使用权，即：

（1）学位获得者必须按规定提交学位论文（包括纸质印刷本及电子版）；

（2）为教学和科研目的，学校可以将公开的学位论文作为资料在图书馆等场所提供校内师生阅读等服务；

（3）根据教育部有关规定，中央民族大学向教育部指定单位提交公开的学位论文；

（4）学位论文作者授权学校向中国学术期刊（光盘）电子出版社提交规定范围的学位论文及其电子版并收入相应学位论文数据库，通过其相关网站对外进行信息服务。同时本人保留在其他媒体发表论文的权利。

本人承诺：本人的学位论文是在中央民族大学学习期间创作完成的作品，并已通过论文答辩；提交的学位论文电子版与纸质本论文的内容一致，如因不同造成不良后果由本人自负。

本人同意遵守上述规定。

（保密的学位论文在解密后适用本授权书，本论文：□不保密，□保密期限至　年　月止）]
    v(24pt)
    align(right)[学位论文作者暨授权人签字：#h(35mm)]
    align(right)[年　　月　　日]
    next()
  }
  let abstract(en:false)={
    set text(font:if en{latin-serif}else{zh-serif},size:14pt,lang:if en{"en"}else{"zh"})
    set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
    section(if en{[ABSTRACT]}else{[摘 要]})
    if en{s("abstract-en")}else{s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(10pt);block({set par(first-line-indent:0pt);strong(if en{[KEY WORDS: ]}else{[关键词：]});kw.join(if en{"; "}else{"；"})})}
  }
  if has(s("abstract")){abstract();next()}
  if has(s("abstract-en")){abstract(en:true);next()}
  section([目 录],listed:false)
  {
    show outline.entry: set text(font:zh-serif,size:14pt)
    show outline.entry: set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    outline(title:none,depth:3,indent:1em)
  }
  next()
  section([CONTENTS],listed:false)
  {
    let translations=get("headings_en").split("\n")
    show outline.entry: e=>link(e.element.location(),context{
      let y=e.element
      let headings=query(heading).filter(h=>h.numbering!=none and h.outlined and h.level<=3)
      let idx=headings.position(h=>h.location()==y.location())
      let alias=((([摘 要],[Abstract in Chinese])),(([ABSTRACT],[Abstract in English])),(([参考文献],[References])),(([后 记],[Acknowledgements])),(([攻读学位期间发表的学术论文目录],[Publications])))
      let tr=if idx==none{""}else{translations.at(idx,default:"")}
      let match=alias.find(x=>x.first()==y.body)
      let body=if tr!=""{tr}else if match!=none{match.last()}else{y.body}
      set text(font:latin-serif+zh-serif,size:14pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      let nums=counter(heading).at(y.location())
      let prefix=if y.numbering==none{[]}else if appendix-mode.at(y.location()){
        if nums.len()==1{[Appendix #numbering("A",nums.first()) ]}else{[#numbering("A.1",..nums) ]}
      }else if nums.len()==1{[Chapter #nums.first() ]}else if nums.len()==2{[Section #nums.last() ]}else{[#numbering("1",nums.last()) ]}
      e.indented(prefix,[#body#h(.25em)#box(width:1fr,repeat[.])#h(.25em)#e.page()])
    })
    outline(title:none,depth:3,indent:1em)
  }
  next()
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let fmt(..a)={
    let z=a.pos()
    if z.len()==1{[第#numbering("一",z.first())章 ]}else if z.len()==2{[第#numbering("一",z.last())节 ]}else if z.len()==3{numbering("一、",z.last())}else if z.len()==4{numbering("（一）",z.last())}else{numbering("1.",z.last())}
  }
  let render(c, app:false)={
    set heading(numbering:if app{(..a)=>if a.pos().len()==1{[附录 #numbering("A",a.pos().first()) ]}else{numbering("A.1",..a.pos())}}else{fmt})
    let n(x)=if app{numbering("A-1",counter(heading).get().first(),x)}else{numbering("1-1",counter(heading).get().first(),x)}
    set figure(numbering:n)
    set math.equation(numbering:n=>[(#(if app{numbering("A-1",counter(heading).get().first(),n)}else{numbering("1-1",counter(heading).get().first(),n)}))])
    show heading.where(level:1): it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    c
  }
  render(s("body"))
  if has(s("bibliography")) or has(s("bib_manual")){
    next();section([参考文献])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:2em)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next();counter(heading).update(0)
    appendix-mode.update(true)
    let raw=s("appendix")
    let rr=if raw.has("children"){raw.children}else{(raw,)}
    if not rr.any(x=>x.func()==heading and x.depth==1){render([#heading(level:1,[附录])#raw],app:true)}else{render(raw,app:true)}
  }
  if not blind and has(s("acknowledgements")){next();section([后 记]);s("acknowledgements")}
  let pub=if blind{s("publications-blind")}else{s("publications")}
  if has(pub){next();section([攻读学位期间发表的学术论文目录]);pub}
}
