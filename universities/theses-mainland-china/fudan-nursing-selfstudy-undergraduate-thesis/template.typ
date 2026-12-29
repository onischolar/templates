#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let nm=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let fa=zh-fangsong
  let paint(c,n:12pt,f:face,w:"regular",l:18pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:i,leading:l - n,spacing:l - n,justify:false);c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  set document(title:meta.title,author:nm)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>block(above:6pt,below:5pt,sticky:true,paint(it,n:12pt,f:hei,w:"bold",l:18pt))
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)

  let sheet=(paper:"a4",margin:(top:26mm,bottom:25.4mm,left:28mm,right:28mm),header:none,footer:none,numbering:none)
  let field(c,n:14pt)=paint(c,n:n,f:zh-sans,l:n+5pt)
  page(..sheet,margin:(top:13mm,bottom:25.4mm,left:29mm,right:28mm),{
    v(13pt);align(center,image("school-emblem.jpg",alt:"复旦大学校徽",width:89.85pt));v(47pt)
    ce([复旦大学终身教育学院自学考试本科],n:26pt,f:zh-sans,l:35pt)
    v(36pt);align(center,grid(columns:(auto,auto,auto,auto),column-gutter:57pt,
      ..([毕],[业],[论],[文]).map(c=>paint(c,n:60pt,f:zh-sans,l:67pt))))
    v(59pt)
    let cols=(([题　　目],meta.title),([专业年级],[#g("major")　#p("year")]),([学　　号],p("student_id")),
      ([作　　者],nm.join("、")),([指导教师],p("advisor")),([完成日期],p("date")))
    grid(columns:(38mm,1fr),column-gutter:5mm,row-gutter:8pt,align:left+bottom,
      ..cols.map(((k,v))=>(field(k,n:22pt),field(v,n:17pt))).flatten())
    if not blind and (p("phone")!="" or p("email")!=""){v(12pt);field([学生联系电话：#p("phone")]);v(4pt);field([E - mail：#p("email")])}

  })
  set page(..sheet,margin:(top:23mm,bottom:24mm,left:31.75mm,right:31.75mm))
  set text(font:zh-sans+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:21pt,spacing:21pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>{
    let n=if it.level==1{16pt}else if it.level==2{14pt}else{12pt}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) ]}
    block(above:9pt,below:6pt,sticky:true,field([#num#it.body],n:n))
  }
  ce(meta.title,n:22pt,f:zh-sans,w:"bold",l:32pt)
  if not blind and nm.len()>0{v(13pt);ce(nm.join("、"),n:14pt,f:zh-sans,w:"bold",l:21pt)}
  if q("abstract")!=[]{
    v(12pt)
    set par(first-line-indent:0pt,leading:21pt,spacing:21pt)
    [*摘要：*#q("abstract")]
    if meta.keywords_list.len()>0{[*关键词：*#meta.keywords_list.join("；")]}
  }
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  for c in body{
    if c.func()==heading and c.depth==1 and c.body in ([前言],[引言],[绪论],[小结],[结论]){
      {show heading: it=>block(above:17pt,below:8pt,sticky:true,paint(it.body,n:12pt,f:zh-sans,w:"bold",l:22pt));set heading(numbering:none);c}
    }else{c}
  }
  if q("bibliography") not in ([],none){v(13pt);ce([参考文献],n:14pt,f:zh-sans,w:"bold",l:20pt);v(9pt)
    render-bib(q("bibliography"),size:12pt,leading:13pt,entry-spacing:13pt)}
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
  if q("appendix") not in ([],none){pagebreak(weak:true);render-appendix(q("appendix"), bare:{v(13pt);ce([附录],n:14pt,f:zh-sans,w:"bold",l:20pt)})}
  if not blind and q("acknowledgements")!=[]{v(13pt);ce([致谢],n:14pt,f:zh-sans,w:"bold",l:20pt);q("acknowledgements")}
  if not blind and g("record")!="纸质稿" and (q("advisor-opinion") not in (none,[]) or q("committee-opinion") not in (none,[]) or q("integrity-review") not in (none,[])){block(width:100%,above:6pt,below:6pt,[评分及审查意见在纸质稿的毕业论文评分记录中输出，请选择纸质稿。])}
  if not blind and g("record")=="纸质稿"{
    pagebreak(weak:true)
    ce([毕 业 论 文 评 分 记 录],n:20pt,f:hei,w:"bold",l:29pt);v(11pt)
    table(columns:(26mm,1fr,26mm,1fr),stroke:.55pt,inset:(x:6pt,y:7pt),align:left+horizon,
      [姓 名],nm.join("、"),[准考证号],p("student_id"),[指导老师],p("advisor"),[专 业],g("major"),
      [论文题目],meta.title,[评分（百分制）],p("score"))
    let area(label,c)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:(x:.55pt,bottom:.55pt),inset:(x:7pt,y:10pt),{
      paint(label,n:12pt,w:"bold",l:16pt);v(6pt);c
    })
    area([指导教师对论文学术规范的审查意见：],{
      [□ 本人经过尽职审查，未发现毕业论文有学术不端行为。];parbreak()
      [□ 本人经过尽职审查，发现毕业论文有如下学术不端行为：];q("integrity-review");v(15pt)
      align(right,[指导教师签名：　　　　　　　　日期：　年　月　日])
    })
    area([指导教师评语：],{q("advisor-opinion");v(13pt);align(right,[签名：　　　　　　　　年　月　日])})
    area([答辩委员会（小组）或教研室意见：],{q("committee-opinion");v(13pt);align(right,[签名：　　　　　　　　年　月　日])})
    area([参加本课题同组人员姓名：],p("candidates"))
  }

}
