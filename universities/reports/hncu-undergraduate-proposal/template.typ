#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let p(k)=if named { g(k) } else { "" }
  let s(k)=slots.at(k,default:[])
  let new()=pagebreak(weak:true)
  let face=zh-serif+latin-serif
  let sect(t,c) = block(width:100%,stroke:.5pt,inset:8pt,breakable:true,{
    block(text(weight:"bold",t))
    v(3pt)
    c
  })
  let sign(who) = align(right,[#who：　　　　　　　　年　　 月　　 日])
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true,first-line-indent:(amount:2em,all:true))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:10.5pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:8pt)
  {
    set par(first-line-indent:0pt)
    v(1fr)
    align(center,text(size:18pt,weight:"bold",[学 生 毕 业 设 计（论 文）]))
    v(14pt)
    align(center,text(size:21pt,weight:"bold",[开　题　报　告　书]))
    v(20pt)
    align(center,table(columns:(30mm,106mm),align:center+horizon,stroke:.6pt,inset:9pt,
      [课题名称],text(font:zh-kai,size:15pt,weight:"bold",meta.title),
      [姓　　名],names.join("、"),
      [学　　号],p("student_code"),
      [学　　院],p("college"),
      [专　　业],p("major"),
      [指导教师],p("instructor")))
    v(18pt)
    align(center,if g("report_date") != "" { g("report_date") } else {[年　　　 月　　　 日]})
    v(1.45fr)
  }
  new()
  sect([设计（论文）题目],meta.title)
  sect([课题的根据],s("proposal-basis"))
  sect([课题的主要内容],{
    set heading(numbering:"1.1")
    slots.body
  })
  sect([研究方法],s("proposal-method"))
  sect([完成期限和采取的主要措施],s("proposal-schedule"))
  sect([主要参考资料],{
    if slots.bibliography!=none { render-bib(slots.bibliography) }
    if "appendix" in slots { slots.appendix }
  })
  if named {
    sect([指导教师意见], {
      s("instructor-opinion")
      if "instructor-opinion" not in slots { v(25mm) }
      sign("签名")
    })
    new()
    align(center,text(size:16pt,weight:"bold",[开　题　报　告　会　纪　要]))
    v(4pt)
    {
      set par(first-line-indent:0pt)
      table(columns:(19mm,1fr,22mm,1fr),align:center+horizon,inset:5pt,stroke:.5pt,
        [时间],[],[地点],[],
        table.cell(colspan:2,[与会人员姓名]),table.cell(colspan:2,[职务（职称）]),
        table.cell(colspan:4,s("meeting-participants")))
    }
    sect([会议纪要],{
      s("meeting-minutes")
      if "meeting-minutes" not in slots { v(36mm) }
      align(right,[主持人：　　　　　　记录人：　　　　　　])
      align(right,[年　　 月　　 日])
    })
    sect([指导小组意见],{s("group-opinion");v(10mm);sign("负责人签名")})
    sect([学院意见],{s("school-opinion");v(10mm);sign("负责人签名")})
  }
}
