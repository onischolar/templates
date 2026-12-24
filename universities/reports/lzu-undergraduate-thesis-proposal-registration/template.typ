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
  set page(paper:"a4",margin:(left:30.5mm,right:25.4mm,y:28mm),numbering:none,header:none,
    footer:context align(center,text([— #counter(page).display("1") —],size:10.5pt)))
  set text(size:12pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  [附件 5]
  cent([兰州大学本科毕业论文（设计）开题报告登记表],18pt)
  v(17pt)
  let opts(k,names)={
    let ids=str(get(k)).replace("，",",").split(",")
    names.enumerate().map(((i,n))=>[#(if str(i+1) in ids{[☑]}else{[□]})#n])
  }
  let choices(k,names)=opts(k,names).join([　])
  let named=not blind
  table(columns:(69pt,1.35fr,55pt,.7fr,46pt,1.2fr),stroke:.6pt,inset:(x:4pt,y:7pt),align:center+horizon,
    [学生姓名],names.join("、"),[性别],field("gender"),[学号],field("student_id"),
    [学　　院],field("school"),[年级],field("cohort"),[专业],field("major"),
    [指导教师],field("mentor"),[指导教师],field("co_mentor"),[开题日期],field("date"),
    [论文题目],table.cell(colspan:5,align:left,meta.title),
    [英文题目],table.cell(colspan:5,align:left,get("title_en")),
    table.cell(colspan:6,b([开 题 报 告 内 容])),
    [论文选题来源],table.cell(colspan:5,align:left,grid(columns:(1fr,1fr),row-gutter:4pt,..opts("source",("国家重点研发计划项目","国际合作研究项目","国家社科规划、基金项目","与港、澳、台合作研究项目","国家自然科学基金项目","企、事业单位委托项目","中央、国家各部门项目","外资项目","教育部人文、社会科学研究项目","国防项目","省（自治区、直辖市）项目","学校自选项目","非立项")))),
    [论文类型（划√）],table.cell(colspan:5,choices("work_type",("毕业论文","毕业设计","其他"))),
    [撰写语种（划√）],table.cell(colspan:5,choices("work_language",("中文","英语","法语","德语","俄语","日语","其他"))),
  )
  let row(t,c,f:0pt)=(
    table.cell(align:center+horizon,breakable:true,b(t)),
    table.cell(align:left+top,breakable:true,{c;if c in (none,[]){v(f)}}),
  )
  pagebreak(weak:true)
  table(columns:(69pt,1fr),stroke:.6pt,inset:(x:5pt,y:7pt),align:left+top,
    ..row([是否在实验、实习、工程实践和社会调查等实践性工作中完成论文（划√）],choices("practical",("是","否"))),
    ..row([论文选题的背景及意义],slot("background"),f:58pt),
    ..row([主要研究内容],slots.body),
    ..row([文献资料调研情况],{
      slot("literature-review")
      if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
    },f:58pt),
    ..row([研究方法与技术路线],slot("methods"),f:58pt),
    ..(if named{
      (..row([指导教师审定意见],{slot("mentor-review");v(54pt);align(right,[指导教师签名：  年　月　日])}),
       ..row([学院审定意见],{slot("school-review");v(44pt);align(right,[负责人签名：  年　月　日])}))
    }else{()}),
  )
}
