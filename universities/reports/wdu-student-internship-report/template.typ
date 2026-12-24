#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let p(k)=if named { g(k) } else { "" }
  let s(k)=slots.at(k,default:[])
  let contact=if named {meta.authors.map(a=>a.at("email",default:"")).filter(x=>x!="").join("、")} else {""}
  let new()=pagebreak(weak:true)
  let font=zh-serif+latin-serif
  let th(t)=text(weight:"bold",t)
  let sec(t,c,min:0pt)=block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{
    block(th(t))
    v(4pt)
    c
    if min>0pt { v(min) }
  })
  let sign(t)=align(right,[#t：　　　　　　　　 年　　月　　日])
  let vfield(t,c)=align(left,[#t： #box(width:96mm,stroke:(bottom:.6pt),inset:(bottom:3pt),[#c])])
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:26mm,y:24mm),numbering:none)
  set text(font:font,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:4pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:10.5pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt)
  let internship=g("intern_type")
  v(1fr)
  align(center,text(font:zh-kai,size:23pt,weight:"bold",[武汉东湖学院]))
  align(center,text(size:12pt,[WUHAN DONGHU UNIVERSITY]))
  v(25pt)
  align(center,text(size:24pt,weight:"bold",[学生实习报告]))
  v(24pt)
  align(center,block(width:128mm,{
    for (t,data) in (("专业名称",p("major")),("学号",p("student_code")),("姓名",names.join("、")),
      ("实习类型",internship),("实习单位",p("host_org")),("指导教师",p("supervisor"))) {
      vfield(t,data)
      v(8pt)
    }
  }))
  align(center,if g("report_date")!="" {[#g("report_date")]} else {[年　　 月　　 日]})
  v(1fr)
  align(center,[武汉东湖学院教务处制])
  new()
  table(columns:(22mm,1fr,21mm,1fr,20mm,38mm),stroke:.5pt,inset:5pt,align:center+horizon,
    [姓 名],names.join("、"),[专业班级],p("intern_class"),[联系方式],contact,
    [校内指导老师],[#p("supervisor")],[职称],[#p("supervisor_rank")],[联系方式],[#p("supervisor_contact")],
    [实习类型],[#internship],[实习形式],[#g("intern_form")],[起止时间],[#g("intern_period")],
    [实习单位],[#p("host_org")],[地址],table.cell(colspan:3,[#p("host_address")]),
    [实习单位指导教师],[#p("host_supervisor")],[职务],[#p("host_rank")],[联系方式],[#p("host_contact")])
  sec("一、实习单位简介",s("intern-company"),min:12mm)
  sec("二、实习目的",s("intern-purpose"),min:12mm)
  sec("三、实习内容",s("intern-description"),min:12mm)
  sec("四、实习具体安排",s("intern-plan"),min:12mm)
  new()
  block(th("五、实习日志"))
  if "intern-log" in slots { s("intern-log") }
  else {
    for i in range(4) {
      block(width:100%,stroke:.5pt,inset:7pt,{
        block[日期：]
        block[地点：]
        block[实习内容：]
        v(12mm)
        block[完成情况：]
        v(6mm)
      })
    }
  }
  new()
  sec("六、实习总结",{
    set heading(numbering:"1.1")
    slots.body
    if "appendix" in slots { slots.appendix }
    if slots.bibliography!=none { render-bib(slots.bibliography) }
    v(1fr)
  })
  if named {
    new()
    table(columns:(1.75fr,1fr,1fr,1fr,1fr,1fr),stroke:.5pt,inset:5pt,align:center+horizon,
      [七、考核单位意见],[□ 优秀 90],[□ 良好 80],[□ 中等 70],[□ 及格 60],[□ 不及格 0],
      table.cell(colspan:6,align:left,{[实习单位评语：];s("host-assessment");v(14mm)}),
      table.cell(colspan:3,[实习单位：（公章）]),table.cell(colspan:3,[考核人签字： 年　月　日]),
      table.cell(colspan:6,align:left,{[八、校内指导教师评语];s("supervisor-assessment");v(14mm);sign("指导教师签字")}),
      [实习单位评语与成绩评定 20%],table.cell(colspan:5,[]),
      [实习日记成绩评定 30%],table.cell(colspan:5,[]),
      [实习总结成绩评定 50%],table.cell(colspan:5,[]),
      [总分],table.cell(colspan:5,[]),
      table.cell(colspan:6,align:left,{[九、学院意见];s("college-assessment");v(10mm);sign("（公章）")}))
  }
}
