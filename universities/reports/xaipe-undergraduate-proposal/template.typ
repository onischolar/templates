#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))

  let sheet=(paper:"a4",margin:(left:41.8mm,right:31.8mm,y:25.4mm),numbering:none,header:none,footer:none)
  page(..sheet,{
    align(center,image("wordmark.jpeg",alt:"西安体育学院校名",width:307pt))
    v(20pt);cent([本科生毕业论文（设计）开题报告],22pt)
    v(22pt);align(center,image("seal.jpeg",alt:"西安体育学院校徽",width:171pt))
    v(34pt)
    let pairs=(( [论文题目：],meta.title),([学生姓名：],names.join("、")),([学生学号：],field("student_id")),([所学专业：],field("major")),([所属学院：],field("school")),([指导教师：],[#field("mentor")　（#field("mentor_rank")）]),([所属学院：],field("mentor_school")))
    grid(columns:(106pt,1fr),row-gutter:9pt,align:left+horizon,
      ..pairs.map(((a,c))=>(b(a),block(width:100%,stroke:(bottom:.5pt),c))).flatten())
    v(34pt);align(center,[教务处制表  #field("date")])
  })
  page(..sheet,{
    v(16pt);cent([填表说明],20pt)
    v(30pt)
    set text(size:12pt)
    enum([由学生本人在指导教师指导下如实填写。],[正文采用小四宋体、1.5倍行距；A4双面，左侧装订。],
      [签名和落款日期由本人亲笔填写；表格空间不足时可延页。],[指导教师审核签署意见。])
  })
  set page(..sheet,header:{
    grid(columns:(auto,auto,1fr),align:bottom,gutter:3pt,image("header-mark.png",alt:"西安体育学院校徽",width:30pt),image("header-name.png",alt:"西安体育学院校名",width:97pt),align(right,text([本科生毕业论文（设计）开题报告],size:10.5pt)))
    line(length:100%,stroke:.5pt)
  },header-ascent:22%)
  set text(size:12pt)
  set par(leading:8.5pt,spacing:8.5pt,first-line-indent:0pt)
  cent([本科生毕业论文（设计）开题报告],18pt)
  v(16pt)
  let section(t,c)=block(width:100%,stroke:.7pt,breakable:true,below:0pt,inset:6pt,{
    block(sticky:true,b(t));c;if c in (none,[]){v(47pt)}
  })

  table(columns:(65pt,1fr),align:left+horizon,stroke:.7pt,inset:6pt,
    b([论文题目]),meta.title,b([课题来源]),{
      let i=str(get("topic_origin"))
      for (n,t) in ("结合专业实习实践选题","面向社会实际调查选题","基于课程学习与学术探索选题","依托教师教研或科研项目选题","基于大学生创新创业训练计划项目选题").enumerate(){
        [#(if i==str(n+1){[☑]}else{[□]}) #t]
        parbreak()
      }
    })
  section([选题背景、目的和意义],slot("background"))
  section([国内外研究现状综述],slot("review"))
  section([研究主要内容、研究重点和难点及预期研究结果],slots.body)
  section([研究方法、研究思路和技术路线],slot("method"))
  section([研究进度安排],slot("schedule"))
  section([参考文献（不少于15篇）],if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:12pt,leading:7pt,entry-spacing:7pt)})

  if not blind{
    section([指导教师意见],slot("mentor-evaluation"))
    align(right,[[审查结果：□同意开题　□不同意开题]\ 指导教师（签字）：  日期：　　年　月　日])
    section([学院意见],slot("school-evaluation"))
    [审查结果：#if field("decision")==""{[□同意　□不同意]}else{field("decision")}]
    align(right,[学院负责人（签字）：  学院（盖章）：  时间：　　年　月　日])
  }
}
