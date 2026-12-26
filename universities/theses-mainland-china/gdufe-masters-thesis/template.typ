#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(none,[(续)],[(续)]),repeat-caption:true)
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let pro=m("degree")=="professional"
  let kind=if pro{"专业"}else{"学术"}
  let label=kind+"学位硕士论文"
  let title=m("title")
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:22mm))
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let centerline(c,size:16pt,font:zh-serif,weight:"regular",leading:8pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:leading)
    align(center,text(c,font:font,size:size,weight:weight))
  })
  let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(left,[#c]))
  let fields(rows)=block(width:100%,inset:(left:24mm,right:18mm),{
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,row-gutter:10pt,
      ..rows.map(((a,b))=>(a,field(b))).flatten())
  })
  let degree-fields=(
    (if pro{[专业学位名称]}else{[专　业　名　称]},m("major")),
    ([学 位 申 请 人],name),
    (if pro{[指　导　教　师]}else{[导师姓名及职称]},private("supervisor")),
    ([学　　　　　号],private("student_id")),
    ([入　学　时　间],private("entry_date")),
  )
  page(..sheet,numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    [分类号：#m("classification")　UDC：#m("udc")]
    parbreak()
    [密　级：#m("secrecy")]
    parbreak()
    [编　号：#private("serial")]
    v(11mm)
    centerline([廣東財經大學],size:28pt,font:zh-kai,weight:"bold")
    centerline([GUANGDONG UNIVERSITY OF FINANCE & ECONOMICS],size:10.5pt,font:latin-serif)
    v(9mm)
    line(length:100%,stroke:.6pt)
    v(5mm)
    centerline(label,size:28pt,font:zh-sans,weight:"bold")
    v(1fr)
    centerline(title,size:22pt,weight:"bold",leading:11pt)
    if m("title_en")!=""{v(6pt);centerline(m("title_en"),size:18pt,font:latin-serif,weight:"bold",leading:8pt)}
    v(1fr)
    fields(degree-fields)
    v(1fr)
    centerline(m("date"),size:14pt,weight:"bold")
    v(6mm)
  })
  page(..sheet,numbering:none,header:none,footer:none,{
    centerline(label,size:24pt)
    v(1fr)
    centerline(title,size:22pt,weight:"bold",leading:10pt)
    if m("title_en")!=""{v(6pt);centerline(m("title_en"),size:18pt,font:latin-serif,weight:"bold")}
    v(1fr)
    fields(degree-fields)
    v(8mm)
    fields((( [论文提交日期],m("submission_date")),([论文答辩时间],m("defense_date"))))
    v(8mm)
    fields((([答辩委员会主席],private("chair")),([答辩委员会委员],private("committee")),([],[])))
    v(1fr)
  })
  if not meta.is_blind and (name!="" or has("declaration") or has("authorization")){
    page(..sheet,numbering:none,header:none,footer:none,{
      set text(size:12pt)
      set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt)
      centerline([广东财经大学学位论文原创性声明],size:16pt,font:zh-sans,weight:"bold")
      v(14pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：所呈交的学位论文是本人在导师的指导下独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。因本学位论文引起的法律后果完全由本人承担。]
      }
      v(18pt)
      align(right,[学位论文作者签名：#h(28mm)])
      align(right,[签字日期：　年　月　日])
      v(28pt)
      centerline([广东财经大学学位论文版权使用授权书],size:16pt,font:zh-sans,weight:"bold")
      v(14pt)
      if has("authorization"){s("authorization")}else{
        [本学位论文作者完全了解广东财经大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅。本人授权广东财经大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
        centerline([（保密的学位论文在解密后适用本授权书）],size:12pt)
      }
      v(22pt)
      grid(columns:(1fr,1fr),align:left+top,row-gutter:8pt,
        [学位论文作者签名：],[导师签名：],
        [签字日期：　年　月　日],[签字日期：　年　月　日])
    })
  }
  let front(t,listed:true,en:false)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:40pt,centerline(it.body,size:18pt,font:if en{latin-serif}else{zh-sans},weight:"bold"))
    heading(t,numbering:none,outlined:listed)
  }
  let body-nodes(c)=if c.has("children"){c.children}else{(c,)}
  let chapters=body-nodes(slots.body).any(x=>x.func()==heading)
  let numbering-for(loc)={
    let main=query(<gdufe-main-start>).first(default:none)
    if main!=none and loc.page()>=main.location().page(){"1"}else{"I"}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:zh-serif,size:12pt)
    #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(numbering-for(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  if has("abstract") or has("abstract-en") or chapters{
    set page(..sheet,header:none,numbering:"I",number-align:center+bottom,footer-descent:7.9mm)
    counter(page).update(1)
    if has("abstract"){
      front([摘　要])
      s("abstract")
      if meta.keywords_list.len()>0{v(20pt);[#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      front([ABSTRACT],en:true)
      {
        set text(font:latin-serif)
        set par(first-line-indent:0pt)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{v(20pt);[#strong[Key Words: ]#meta.keywords_en_list.join("; ")]}
      }
      pagebreak(weak:true)
    }
    if chapters{
      front([目　　录])
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
  }
  let running=block(width:100%,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    grid(columns:(auto,1fr),column-gutter:10pt,align:left+top,
      [广东财经大学#label],
      align(right,if m("short_title")!=""{m("short_title")}else{title}))
    v(3pt)
    line(length:100%,stroke:.45pt)
  })
  if not meta.is_blind and slots.body not in (none,[],[ ]){pagebreak(to:"odd",weak:true)}
  set page(..sheet,header:running,header-ascent:10.4mm,numbering:"1",number-align:center+bottom,footer-descent:7.9mm)
  counter(page).update(1)
  [#metadata(none)<gdufe-main-start>]
  set heading(numbering:if m("numbering_style")=="text"{(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}else if n.len()==2{[第#numbering("一",n.last())节]}else{numbering("1.1",..n)}
  }}else{"1.1"})
  show heading.where(level:1):set heading(supplement:[章])
  show heading:it=>{
    let size=(16pt,15pt,14pt,12pt).at(it.level - 1,default:12pt)
    set text(font:zh-strong,size:size,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:calc.max(0pt,20pt-size),spacing:0pt)
    block(width:100%,sticky:true,
      above:if it.level==1{20pt}else if it.level==2{14pt}else if it.level==3{11pt}else{8pt},
      below:if it.level==1{20pt}else if it.level==2{14pt}else if it.level==3{11pt}else{8pt},it)
  }
  let fig-number(n)=numbering("1-1",counter(heading).get().first(),n)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  set figure(numbering:fig-number,gap:6pt)
  show figure:set block(above:20pt,below:20pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:5pt,align:center+horizon)
  set math.equation(numbering:n=>[(#fig-number(n))],supplement:[式],number-align:right)
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if has("bibliography"){
    heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    set figure(numbering:n=>numbering("A-1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A-1",counter(heading).get().first(),n))])
    if not body-nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("publications") and not meta.is_blind{heading([攻读学位期间科研成果],numbering:none);s("publications")}
  if has("postscript") and not meta.is_blind{heading([后记],numbering:none);s("postscript")}
  if has("acknowledgements") and not meta.is_blind{heading([致谢],numbering:none);s("acknowledgements")}
}
