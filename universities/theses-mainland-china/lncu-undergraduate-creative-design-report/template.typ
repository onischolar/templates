#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let protected(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let fang=zh-fangsong+latin-serif
  let head(..ss)={
    let ns=ss.pos()
    if ns.len()==1 {[#numbering("一",ns.last())、]}
    else if ns.len()==2 {[（#numbering("一",ns.last())）]}
    else if ns.len()==3 {[#ns.last().]}
    else if ns.len()==4 {[（#ns.last()）]}
    else {[#ns.last())]}
  }
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:30mm,right:23mm,top:23mm,bottom:26mm),header-ascent:8mm,footer-descent:9mm)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:head)
  show heading: set text(font:hei,size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading: set block(above:9pt,below:9pt)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(above:17pt,below:17pt)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:2): h=>block(inset:(left:28pt),h)
  show heading.where(level:3): h=>block(inset:(left:24pt),h)
  show heading.where(level:4): set text(size:12pt,font:cn)
  show heading.where(level:4): set block(above:6.5pt,below:6.5pt)
  show heading.where(level:4): h=>block(inset:(left:24pt),h)
  let chapfig(k)={
    let hs=counter(heading).get()
    [#calc.max(1,hs.at(0,default:1)).#calc.max(1,hs.at(1,default:1))-#k]
  }
  show figure.where(kind:image): set figure(numbering:chapfig)
  show figure.where(kind:table): set figure(numbering:chapfig)
  set figure.caption(separator:[：])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:hei,size:10.5pt,weight:"regular")
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(font:cn,size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    set page(margin:(x:24mm,top:23mm,bottom:26mm))
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      v(16mm)
      image("official-cover-heading.png",alt:"辽宁传媒学院校徽及中英文校名，毕业设计创作报告",width:156mm)
      v(19mm)
      block(text(font:hei,size:18pt,weight:"regular",meta.title))
      if g("subtitle")!="" {block(text(font:fang,size:14pt)[——#g("subtitle")])}
      v(.55fr)
      let fields=(
       ([学　　部],protected("department")),([专　　业],protected("major")),
       ([年级班级],protected("group")),([姓　　名],authors.join("、")),
       ([学　　号],protected("student_no")),([指导教师],protected("supervisor")))
      block(width:110mm,text(size:18pt,grid(columns:(auto,1fr),align:(left,center),row-gutter:12pt,column-gutter:19pt,
        ..fields.map(x=>(strong(x.first()),block(width:100%,stroke:(bottom:.45pt),strong(x.last())))).flatten())))
      v(.55fr)
      text(size:18pt,weight:"bold")[辽 宁 传 媒 学 院]
      parbreak()
      text(size:18pt,weight:"bold",if g("date")!="" {g("date")} else {[年　　 月　　 日]})
      v(11mm)
    })
  }
  pagebreak(weak:true)
  if named and g("declaration_pdf")!="" {
    oni-embed-pdf-pages(g("declaration_pdf"));pagebreak(weak:true)
  } else if named {
    let sign()=align(center,[作　者（签字）：#box(width:70pt,stroke:(bottom:.5pt))[ ]#h(12pt)日　期：#box(width:70pt,stroke:(bottom:.5pt))[ ]])
    align(center,text(font:hei,size:16pt,weight:"bold")[毕业论文（设计、创作）原创性声明]);v(12pt)
    if s("declaration")!=none{s("declaration")}else{[本人郑重声明：本毕业论文（设计、创作）的所有工作，是在导师的指导下，由作者本人独立完成的。有关观点、方法、数据和文献的引用已在文中指出，并与参考文献相对应。除文中已注明引用的内容外，本毕业论文（设计、创作）不包含任何其他个人或集体已经公开发表的作品成果。对本毕业论文（设计、创作）的研究做出重要贡献的个人和集体，已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]}
    v(10pt);sign();v(35pt)
    align(center,text(font:hei,size:16pt,weight:"bold")[毕业设计版权使用授权书]);v(12pt)
    if s("authorization")!=none{s("authorization")}else{[本人郑重声明：本毕业设计作者完全了解辽宁传媒学院有关保留、使用毕业设计的规定，即：辽宁传媒学院有权保留并向国家有关部门或机构送交毕业设计的复印件和电子文件，允许毕业设计被查阅和借阅。本人授权辽宁传媒学院可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其它复制等手段保存、汇编学位论文。];parbreak();[（保密的学位论文在解密后适用本授权书）]}
    v(10pt);sign();pagebreak(weak:true)
  }
    block({
    heading(outlined:false,numbering:none)[毕业设计创作报告基本信息]
    set par(first-line-indent:0pt,justify:false)
    let r(label,val)=([#label],table.cell(colspan:5,align:left+horizon,val))
    let author-row(i)=([作者姓名#(i+1)],authors.at(i,default:""),[担任职责],
      table.cell(colspan:3,protected("role_"+str(i+1))))
    let wide-names=protected("supervisor").clusters().len()>8 or authors.any(a=>a.clusters().len()>4)
    table(columns:if wide-names{(96pt,90pt,75pt,65pt,80pt,1fr)}else{(106pt,53pt,86pt,61pt,80pt,1fr)},stroke:.6pt,inset:6pt,align:left+horizon,
      ..r([创作报告题目],meta.title),..r([创作报告作品题目],g("work_title")),
      [作品类别],g("work_kind"),[创作时间],g("creation_time"),[创作小组人数],g("group_size"),
      [指导教师姓名],protected("supervisor"),[指导教师职称],table.cell(colspan:3,protected("supervisor_rank")),
      ..range(calc.max(3,authors.len())).map(author-row).flatten())
    block(width:100%,stroke:.6pt,inset:6pt,above:0pt,breakable:true,{
      [简介]
      if s("work-introduction")!=none {parbreak();s("work-introduction")} else {v(30pt)}
    })
  })
  pagebreak(weak:true)
  let folio()=context align(center,text(font:latin-serif,size:9pt,counter(page).display()))
  set page(numbering:"I",footer:folio())
  counter(page).update(1)
  let terms(k,l,sep)={
    let ks=meta.at(k,default:())
    if ks.len()>0 {parbreak();v(6.5pt);[#strong(l)#ks.join(sep)]}
  }
  if s("abstract")!=none {
    heading(outlined:false,numbering:none)[摘　要];s("abstract");terms("keywords_list",[关键词：],"；");pagebreak(weak:true)
  }
  if s("abstract-en")!=none {
    heading(outlined:false,numbering:none)[#text(font:latin-serif)[ABSTRACT]];s("abstract-en");terms("keywords_en_list",[Keywords: ],"; ");pagebreak(weak:true)
  }
  set page(numbering:none,footer:none)
  heading(outlined:false,numbering:none)[目　录]
  {set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt);outline(title:none,depth:2,indent:2em)}
  pagebreak(weak:true)
  set page(numbering:"1",footer:folio(),header:align(center,{
    text(size:10.5pt)[辽宁传媒学院本科毕业设计创作报告];v(0pt);line(length:100%,stroke:.5pt)
  }))
  counter(page).update(1)
  if s("introduction")!=none {v(26pt)
    let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let root= intro-nodes.position(it=>it.func()==heading and it.depth==1)
    if root==none{heading(numbering:none)[绪　论]}else{{set heading(numbering:none);intro-nodes.at(root)}}
    v(12pt)
    if root==none{intro-content}else{(intro-nodes.slice(0,root)+intro-nodes.slice(root+1)).join()}
    pagebreak(weak:true)}
  {
    show heading.where(level:1): h=>{
      if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      h
    }
    show heading.where(level:2): h=>{
      if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      h
    }
    slots.body
  }
  if s("conclusion")!=none { pagebreak(weak:true);v(26pt);heading(numbering:none)[结　语];v(12pt);s("conclusion") }
  if slots.at("bibliography",default:none) not in (none,[]){
    pagebreak(weak:true);heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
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
  if s("appendix")!=none {pagebreak(weak:true);render-appendix(s("appendix"), bare:{pagebreak(weak:true);heading(numbering:none)[附　录]})}
  if named and s("acknowledgements")!=none {pagebreak(weak:true);heading(numbering:none)[致　谢];s("acknowledgements")}
  if s("back-cover")!=none {pagebreak(weak:true);set page(numbering:none,header:none,footer:none);s("back-cover")}
}
