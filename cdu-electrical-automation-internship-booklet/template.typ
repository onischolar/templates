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
  let independent=get("placement")=="independent"
  let sheet=(paper:"a4",margin:(x:25mm,y:25mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  page(..sheet,{
    set par(first-line-indent:0pt)
    v(34pt)
    align(center,image("official-mark.png",width:379pt))
    v(36pt);align(center,text([毕业实习报告册],size:34pt,weight:"bold",font:zh-kai))
    v(65pt)
    let rows=(([专　业],field("major")),([姓　名],names.join("、")),([学　号],field("student_id")),([班　级],field("class_name")),([实习单位],field("unit")),([实习类别],if independent{[分散实习]}else{[集中实习]}),([校外指导教师],field("mentor")),([实习起止时间],if field("period")==""{[年　月　日　至　年　月　日]}else{field("period")}))
    align(center,grid(columns:(126pt,222pt),row-gutter:12pt,align:left+horizon,
      ..rows.map(((a,c))=>(text(a,size:14pt,font:zh-sans),block(width:100%,stroke:(bottom:.55pt),text(c,size:14pt)))).flatten()))
    v(41pt);align(center,[电子信息与电气工程学院制  #if field("date")==""{[年　月]}else{field("date")}])
  })
  page(..sheet,{
    cent([填写说明],20pt)
    v(25pt)
    enum([实习类别分集中实习和分散实习。],[分散实习学生提交表1并置于表2之前；集中实习不打印表1。],[附表按其栏内要求填写。])
  })
  if independent and not blind{
    page(..sheet,{
      cent([分散实习申请表],19pt)
      v(22pt)
      table(columns:(62pt,1fr),stroke:.6pt,inset:7pt,
        [分散实习申请],table.cell(align:left+top,breakable:true,{slot("independent-application");v(135pt);align(right,[学生签字：  家长签字：  年　月　日])}),
        [实习接收单位意见],table.cell(breakable:true,{v(100pt);[□同意接收　　□不同意接收];align(right,[（单位盖章）])}))
    })
  }
  page(..sheet,{
    cent([学生实习周志及校外指导教师指导记录表],19pt)
    v(22pt)
    let dates=field("weekly_dates").replace("｜","|").split("|")
    let weekly=range(1,9).map(i=>{
      let vbody=slot("week-"+str(i));let tutor=if blind{[]}else{slot("week-"+str(i)+"-mentor")}
      ([第#i 周],dates.at(i - 1,default:""),table.cell(breakable:true,{vbody;if vbody==[]{v(38pt)}}),table.cell(breakable:true,tutor))
    }).flatten()
    table(columns:(35pt,70pt,1fr,1fr),stroke:.6pt,inset:5pt,align:left+top,
      table.header([序号],[日期],[实习内容],[教学实习指导记录]),..weekly)
    if not blind{align(right,[校外指导教师签字：　　　　　　学生签字：])}
  })
  if not blind{
    page(..sheet,{
      cent([成都大学电子信息与电气工程学院毕业实习鉴定表],17pt)
      v(18pt)
      let scores=field("assessment").replace("｜","|").split("|")
      let items=(
        ("环境和可持续发展理解评价：理解环境保护、资源利用、生态保护及其与经济发展的平衡。",10),
        ("工程项目环境影响判断评价：识别项目各阶段环境影响并提出应对措施。",10),
        ("职业规范知识储备评价：能应用工程实践涉及的人文、环境、法律、安全和伦理知识。",10),
        ("工程职业道德践行评价：实事求是、客观诚信，严格遵守相关职业规范。",10),
        ("工程师社会责任履行评价：在项目决策中考虑公众安全、健康和环境责任。",10),
        ("跨学科团队合作能力评价：与团队成员沟通协作并分享不同学科知识。",20),
        ("团队成员角色责任胜任评价：明确自身分工，履行任务并积极参与团队讨论。",10),
        ("团队组织管理能力评价：组织工作流程、安排分工、协调问题并推进项目。",10),
        ("终身学习能力评价：总结学习成果，自主学习并提升能力以适应专业发展。",10))

      table(columns:(1fr,57pt,94pt),stroke:.6pt,inset:6pt,align:left+horizon,
        table.cell(colspan:3,[姓名：#names.join("、")　专业：#field("major")　班级：#field("class_name")　学号：#field("student_id")]),
        table.cell(colspan:3,[实习单位：#field("unit")　　实习时间：#field("period")]),
        [评价项目及要求],[最高分],[实习单位评分],
        ..items.enumerate().map(((i,(t,n)))=>(t,str(n),scores.at(i,default:""))).flatten(),
        [综合实习单位评分和学院评分的课程总成绩],[合计],field("total"),
        table.cell(colspan:3,align:left+top,[实习单位意见：  #slot("organization-review") #v(60pt)]),
        table.cell(colspan:3,align(right,[企业盖章　　年　月　日])))
    })
  }
  set page(..sheet,footer:context align(center,text(counter(page).display("1"),size:10.5pt)))
  counter(page).update(1)
  cent([实习总结报告],19pt)
  v(16pt)
  slots.body
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
