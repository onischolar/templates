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
  set text(font:zh-serif+latin-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:20.5pt,leading:20.5pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold"))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold")
  set page(paper:"a4",margin:(x:30mm,y:28mm),numbering:none,header:align(center,line(length:100%,stroke:.6pt)),header-ascent:26%,footer:none)
  text([附件 3：],size:10.5pt)
  v(15pt)
  align(center,text([文学院师范教育实习 \ 教学设计模板],size:16pt,font:zh-sans,weight:"bold"))
  v(12pt)
  [实习学校：#field("school")]
  if not blind{[　　　　　　　　　　实习学校指导老师签字：]}
  v(23pt)
  [教材版本：#get("textbook")]
  v(13pt)
  let mini(cells)={set par(leading:3pt,spacing:3pt);table(columns:(53pt,65pt,35pt,52pt,51pt,29pt,51pt,1fr),align:left+horizon,
    stroke:.5pt,inset:(x:3pt,y:4pt),rows:auto,..cells)}
  mini((
    [教师],text(names.join("、"),size:10.5pt),[年级],get("grade"),[学生人数],get("pupils"),[授课时间],field("time"),
    [教学内容],table.cell(colspan:3,meta.title),[课时安排],[#get("duration") 学时],[授课类型],get("class_type"),
  ))
  v(-0.5pt)
  let row(l,c,n)=(
    table.cell(breakable:true,text(l,weight:"bold",font:zh-sans)),
    table.cell(breakable:true,{c;if c==[]{v(n)}}),
  )
  let hints(rows,s)={
    if s==[]{
      for (l,n) in rows{l;v(n)}
    }else{s}
  }
  table(columns:(53pt,1fr),align:left+top,stroke:.5pt,inset:4pt,
    ..row([一、学情 \ 分析],slot("analysis"),68pt),
    ..row([二、教材 \ 分析],slot("materials-analysis"),68pt),
    ..row([三、教学 \ 目标设计],hints((([知识与技能],16pt),([过程与方法],16pt),([情感态度与价值观],22pt)),slot("goals")),68pt),
    ..row([四、教学 \ 重点难点],hints((([教学重点：],55pt),([教学难点：],59pt)),slot("key-points")),68pt),
    ..row([五、教学 \ 策略设计],hints((([1、教学方法：],72pt),([2、教学手段：],72pt)),slot("strategy")),68pt),
    ..row([六、教学 \ 过程设计],slots.body,263pt),
    ..row([七、作业 \ 设计],slot("assignments"),70pt),
    ..row([八、板书 \ 设计],slot("blackboard"),70pt),
    ..row([九、教学 \ 反思],slot("reflection"),75pt),
  )
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
