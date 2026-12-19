#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a=>a.name) } else { () }
  let g(k) = meta.at(k,default:"")
  let p(k) = if named { g(k) } else { "" }
  let s(k) = slots.at(k,default:[])
  let face = zh-serif + latin-serif
  let next() = pagebreak(weak:true)
  let subtitle(t) = block(above:9pt, below:7pt, text(font:zh-sans, weight:"bold", t))
  let sign(label) = align(right,[#label：　　　　　　　　年　　 月　　 日])
  let linefield(k,v) = grid(columns:(31mm,1fr),align:(left+bottom,center+bottom),
    [#k：], block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),[#v]))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true,first-line-indent:(amount:2em,all:true))
  show heading: set block(above:8pt,below:6pt)
  show heading: set text(font:zh-sans,size:12pt,weight:"bold")
  show figure.caption: set text(size:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    v(1fr)
    align(center,text(font:zh-kai,size:24pt,weight:"bold",[湖南应用技术学院]))
    align(center,text(font:latin-serif,size:12pt,[Hunan Applied Technology University]))
    v(20pt)
    align(center,text(font:zh-sans,size:21pt,weight:"bold",[本科生毕业设计（论文）开题报告书]))
    v(32pt)
    align(center,block(width:127mm,{
      linefield("题　　目",text(size:14pt,meta.title))
      for (label,value) in (("学生姓名",names.join("、")),("学　　号",p("student_code")),
        ("学　　院",p("college")),("专业班级",p("major_class")),("指导教师",p("supervisor"))) {
        v(12pt)
        linefield(label,value)
      }
    }))
    v(22pt)
    align(center,if g("report_date") != "" {[#g("report_date")]} else {[年　　　月　　　日]})
    v(1.35fr)
  }
  next()
  align(center, text(size:14pt,weight:"bold",meta.title))
  subtitle([课题研究现状及该项目研究的目的意义：])
  s("proposal-background")
  subtitle([课题的主要内容（观点）、创新之处：])
  {
    set heading(numbering:"1.1")
    slots.body
  }
  subtitle([研究方法、设计方案或论文撰写提纲：])
  s("proposal-method")
  subtitle([完成期限和预期进度：])
  s("proposal-schedule")
  subtitle([主要参考资料：])
  if slots.bibliography != none {
    text(size:10.5pt,render-bib(slots.bibliography))
  }
  if "appendix" in slots { slots.appendix }
  if named {
    if "supervisor-opinion" in slots {
      subtitle([指导教师意见：])
      s("supervisor-opinion")
      sign("指导教师签名")
    } else {
      block(width:100%,breakable:false,{
        subtitle([指导教师意见：])
        v(19mm)
        sign("指导教师签名")
      })
    }
    next()
    {
      set par(first-line-indent:0pt)
      table(columns:(25mm,1fr,1fr,1fr,1fr,1fr,1fr),align:center+horizon,stroke:.5pt,inset:5pt,
        table.cell(colspan:7,text(size:15pt,weight:"bold",[开题报告会纪要])),
        [时间],table.cell(colspan:3,[]),[地点],table.cell(colspan:2,[]),
        table.cell(rowspan:5,[与会人员]),[姓名],[职称],[姓名],[职称],[姓名],[职称],
        ..range(24).map(i=>[]))
    }
    block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{
      subtitle([会议记录摘要：])
      s("meeting-minutes")
      if "meeting-minutes" not in slots { v(66mm) }
      align(right,[会议主持人：　　　　　　　记录人：　　　　　　　])
      align(right,[年　　 月　　 日])
    })
    block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{
      subtitle([学院毕业设计（论文）工作小组意见])
      s("group-opinion")
      if "group-opinion" not in slots { v(27mm) }
      sign("负责人签名")
    })
  }
}
