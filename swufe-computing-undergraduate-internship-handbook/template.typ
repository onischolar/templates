#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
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
  let sheet=(paper:"a4",margin:(x:30mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:14pt,font:zh-sans+latin-serif)
  set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  page(..sheet,{
    align(left,move(dx:-25.5pt,image("official-wordmark.png",width:154.3pt)))
    let long-cover=(field("school"),field("major"),field("student_id"),field("organization"),names.join("、")).any(x=>x!=none and str(x).len()>14)
    v(if long-cover{48pt}else{77pt});cent([西南财经大学],26pt)
    v(32pt);cent([本科学生实习报告],26pt)
    v(if long-cover{35pt}else{53pt})
    let pairs=(([所在学院：],field("school")),([所在专业：],field("major")),([学生姓名：],names.join("、")),([学生学号：],field("student_id")),([实习单位：],field("organization")))
    {
      set text(size:24pt)
      grid(columns:(121pt,1fr),row-gutter:if long-cover{27pt}else{34pt},align:left+horizon,
        ..pairs.map(((t,c))=>(t,block(width:100%,stroke:(bottom:.6pt),c))).flatten())
    }
    v(if long-cover{28pt}else{39pt})
    align(center,[2026年9月印制])
  })
  set page(..sheet)
  let side(z,c)=(
    table.cell(breakable:true,align:center+horizon,text(z,size:14pt)),
    table.cell(breakable:true,align:left+top,{c}),
  )
  let eval(title,result,tail)=page(..sheet,{
    v(6pt)
    table(columns:(72pt,1fr),stroke:.65pt,inset:6pt,
      ..side(title,{result;if result==[]{v(165pt)};align(right,tail)}))
  })
  cent([说　明],22pt)
  v(24pt)
  enum([实习单位鉴定书必须由实习单位填写并加盖实习单位公章。],
    [每周实习周记由学生本人填写。],
    [实习期间遵守实习单位相关规定。])
  v(32pt)
  table(columns:(72pt,1fr,46pt,1fr,48pt,1fr),stroke:.65pt,inset:6pt,align:left+horizon,
    [学生姓名],names.join("、"),[学号],field("student_id"),[年级],field("grade"),
    [所在学院],field("school"),[专业],field("major"),[班级],field("class_name"),
    [实习单位],table.cell(colspan:5,field("organization")))
  pagebreak(weak:true)
  table(columns:(72pt,1fr),stroke:.65pt,inset:6pt,
    [实习时间],if field("period")==""{[　　年　月　日至　　年　月　日]}else{field("period")},
    ..side([实 \ 习 \ 内 \ 容],{
      text([（简要介绍实习单位及部门的基本情况、具体工作、目标和要求，字数不超过800字）],size:11pt)
      parbreak()
      slot("duties")
      if slot("duties")==[]{v(560pt)}
    }))
  pagebreak(weak:true)
  table(columns:(72pt,1fr),stroke:.65pt,inset:6pt,
    ..side([个 \ 人 \ 总 \ 结],{
      text([（结合实习实践观察和思考，运用相关专业知识分析选定问题，字数不少于3000字）],size:11pt)
      parbreak()
      slots.body
      if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
    }))
  if not blind{
    eval([实 \ 习 \ 所 \ 在 \ 单 \ 位 \ 意 \ 见],slot("unit-review"),[单位公章  年　月　日])
    eval([考 \ 核 \ 意 \ 见 \ 及 \ 考 \ 核 \ 成 \ 绩],slot("school-review"),[考核成绩：#field("score")  指导教师签名：  年　月　日])
    if slot("remarks")!=[]{eval([备 \ 注],slot("remarks"),[])}
    for i in range(1,9){
      let w=slot("week-"+str(i))
      if i==1 or w!=[]{
        page(..sheet,{
          cent([实 习 周 记（　月　日至　月　日　）],16pt)
          v(18pt)
          block(width:100%,stroke:.5pt,breakable:true,inset:7pt,{[本周实习内容：];parbreak();w;if w==[]{v(230pt)}})
          table(columns:(126pt,..range(7).map(i=>1fr)),align:center+horizon,stroke:.5pt,inset:4pt,
            [本周考勤情况],[周一],[周二],[周三],[周四],[周五],[周六],[周日],[出勤√，缺勤×，病假⊕],..range(7).map(i=>[]))
          block(width:100%,stroke:.5pt,inset:7pt,{[实习单位指导教师本周考评意见：];v(55pt);align(right,[指导教师签名：  年　月　日])})
        })
      }
    }
  }
}
