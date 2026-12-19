#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let p(k)=if named { g(k) } else { "" }
  let s(k)=slots.at(k,default:[])
  let f=zh-serif+latin-serif
  let new()=pagebreak(weak:true)
  let h1(t)=align(center,text(font:zh-sans,size:17pt,weight:"bold",t))
  let row(k,v)=grid(columns:(35mm,1fr),align:left+horizon,
    [#k：],block(width:100%,stroke:(bottom:.6pt),inset:(y:3pt),[#v]))
  let sign(t)=align(right,[#t：　　　　　　　　　 年　　月　　日])
  let start(t)={
    align(center,text(size:15pt,weight:"bold",t))
    v(5pt)
    line(length:100%,stroke:.5pt)
    v(5pt)
  }
  let panel(t,c)=block(width:100%,stroke:.55pt,inset:8pt,breakable:true,{
    start(t)
    c
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:none)
  set text(font:f,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:2em,all:true))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:10.5pt)
  {
    set par(first-line-indent:0pt)
    v(10pt)
    align(center,grid(columns:(64.35pt,237.6pt),gutter:10.5pt,align:center+horizon,
      image("school-emblem.jpeg",width:64.35pt),
      image("school-wordmark.png",width:237.6pt)))
    v(7pt)
    align(center,text(size:32pt,[实　习　手　册]))
    v(62pt)
    align(center,block(width:100mm,text(size:18pt,row("实习类型",g("intern_type")))))
    v(84pt)
    align(center,block(width:96mm,{
      for (label,val) in (("学　院","汽车与交通工程学院"),("专　业",p("major")),
        ("班　级",p("class_name")),("学　号",p("student_code")),("姓　名",names.join("、")),
        ("指导教师",p("supervisor")),("实习单位",p("host_org"))) {
        row(label,val)
        v(7pt)
      }
    }))
  }
  if named and "intern-safety" in slots { new();s("intern-safety") }
  new()
  panel([实习计划],{
    if "intern-plan" in slots { s("intern-plan") }
    else {
      set par(first-line-indent:0pt)
      for section in ([一、实习工作小组],[二、实习计划安排],[三、实习目的与要求],[四、实习内容],[五、实习成绩评定]) {
        block(text(weight:"bold",section))
        v(22mm)
      }
    }
  })
  new()
  h1([实习日志])
  v(4pt)
  if "intern-log" in slots { s("intern-log") }
  else {
    table(columns:(24mm,1fr,25mm,26mm),align:center+horizon,inset:7pt,stroke:.5pt,
      table.header(table.cell(rowspan:2,[时间]),[简要记载],table.cell(rowspan:2,[出勤情况]),table.cell(rowspan:2,[备　注]),
        [实习内容及存在的问题]),..range(40).map(i=>[]))
  }
  if named and g("intern_mode")=="independent" {
    new()
    panel([实习单位鉴定],{
      block[鉴定评语：]
      s("host-assessment")
      if "host-assessment" not in slots { v(70mm) }
      align(right,[实习单位：（盖章）])
      sign("实习单位指导教师签名")
    })
  }
  new()
  block(width:100%,stroke:.55pt,inset:8pt,breakable:true,{
    align(center,text(size:15pt,weight:"bold",[实　习　报　告]))
    align(center,text(size:9pt,[（按实习目的、实习单位、实习内容及实习体会等项目撰写，字数不少于3000字）]))
    v(2pt)
    line(length:100%,stroke:.5pt)
    v(4pt)
    set heading(numbering:"1.1")
    slots.body
    if slots.bibliography!=none {
      heading(numbering:none)[参考文献]
      render-bib(slots.bibliography)
    }
    if "appendix" in slots { slots.appendix }
    if named {
      v(8pt)
      sign("实习报告人签名")
    }
  })
  if named {
    new()
    panel([实习答辩],{
      s("defense-minutes")
      if "defense-minutes" not in slots { v(35mm) }
      align(right,[答辩时间：　　年　　月　　日])
    })
    panel([实习评语及综合成绩],{
      table(columns:(1fr,1.15fr,1.15fr,1.15fr,.8fr,.8fr),align:center+horizon,inset:6pt,stroke:.55pt,
        table.cell(rowspan:2,[成绩组成]),table.cell(rowspan:2,[实习工作成绩]),
        table.cell(rowspan:2,[实习报告成绩]),table.cell(rowspan:2,[实习答辩成绩]),
        table.cell(colspan:2,[实习综合成绩]),[百分制],[等级制],
        [评分],[],[],[],[],[])
      v(6pt)
      block[评语：]
      s("supervisor-opinion")
      if "supervisor-opinion" not in slots { v(32mm) }
      sign("实习指导教师签名")
    })
  }
}
