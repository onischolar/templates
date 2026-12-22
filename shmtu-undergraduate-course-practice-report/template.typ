#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let k=meta.at("report_kind",default:"course")
  let course=k=="course"
  let internship=k=="internship"
  let kind=if course{[课程设计]}else if internship{[实习]}else{[实训实践]}
  let p(key)=if named{meta.at(key,default:"")}else{""}
  let slot(key)=slots.at(key,default:none)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:zh-serif+latin-serif,size:if course{14pt}else{12pt},lang:"zh",top-edge:1em,bottom-edge:0pt)
  let gap=if course{10.5pt}else{8pt}
  set par(leading:gap,spacing:gap,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:7pt,below:4pt,sticky:true)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  let panel(body)=block(width:100%,stroke:.5pt,inset:7pt,above:0pt,below:0pt,breakable:true,body)
  let caption(t)=block(above:0pt,below:6pt,sticky:true,text(size:15pt,weight:"bold",t))
  let field(t,x)=block(width:100%,grid(columns:(auto,1fr),column-gutter:6pt,t,block(stroke:(bottom:.6pt),inset:(bottom:2pt),x)))
  {
    set text(font:zh-fangsong+latin-serif,size:15pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    v(79pt);align(center,text(size:26pt,weight:"bold",[上海海事大学本科生]))
    v(23pt);align(center,text(size:26pt,weight:"bold",[#kind#text[报告]]))
    v(75pt)
    pad(left:78.6pt,block(width:100%,{
    field([课程名称：],p("course_name"));v(10pt)
    if course{field([设计题目：],meta.title);field([学　　院：],p("college"))}
    if internship{field([实习单位：],p("placement_unit"));field([起讫日期：],p("date_span"))}
    grid(columns:(1.8fr,1fr),column-gutter:12pt,field([姓　　名：],names.join("、")),field([学号：],p("student_id")))
    v(15pt)
    grid(columns:(1.8fr,1fr),column-gutter:12pt,field([专　　业：],p("major")),field([班级：],p("class_name")))
    v(5pt)
    if not course{field([学　　院：],p("college"))}else{field([成　　绩：],p("grade"))}
    }));v(72pt,weak:true);align(center,[教务处制])
  }
  if slot("body")!=none {
    pagebreak(weak:true)
    if named {
      {
        set text(size:10.5pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        align(center,caption([#kind #if not course {[报告]}成绩评定表]))
        panel([
          1. 平时成绩：　　　　%

          A. 态度认真，遵守校纪，按进度完成全部任务；B. 态度较好，按要求完成任务；C. 表现一般，能完成部分任务；D. 表现较差，未达到进度要求。

          评定分数：
        ])
        panel({
          [2. #if course {[设计质量（报告、设计说明、设计资料及作品等）]}else{[#kind 报告质量]}：　　　　%]

          [A. 全面、系统并达到大纲要求；B. 内容全面、系统；C. 内容较为完整；D. 基本达到大纲要求。]

          if course{[指导教师意见：];slot("reviewer");v(22pt)}else{v(13pt)};[评定分数：]
        })
        if course{panel({[3. 答辩情况记录（可选）：　　　　%];slot("defense");v(18pt);[评定分数：]})}
        if course {
          panel({[4. 总分：];v(16pt);align(right,[指导教师：　　　　　])})
        }else{
          panel({[3. 总分：];v(14pt)})
          panel({[4. 指导教师评语：];slot("reviewer");v(26pt);align(right,[指导教师：　　　　　])})
        }
        [注：报告交指导教师留存归档。成绩分优、良、中、及格、不及格五级。]
      }
      pagebreak(weak:true)
    }
    if internship {
      panel({caption([一、实习日志（主要记载实习期间的内容、心得及体会）]);slot("practice-notes");if slot("practice-notes")==none{v(72pt)}})
    }else if not course {
      panel(caption([一、实训实践任务]))
      table(columns:(65pt,1fr,44pt,1fr),stroke:.5pt,inset:5pt,align:left+horizon,
        [地点],table.cell(colspan:3,p("practice_place")),[时间],p("practice_time"),[方式],p("practice_mode"),
        [目的],table.cell(colspan:3,align:left+top,p("practice_goal")),[主要内容],table.cell(colspan:3,align:left+top,slot("practice-notes")),
        [进度安排],table.cell(colspan:3,align:left+top,p("practice_plan")),[注意事项],table.cell(colspan:3,slot("practice-safety")))
    }
    if course {
      align(center,caption([课程设计报告文本要求]))
      {
        set text(font:zh-fangsong+latin-serif)
        [1. 按课程设计指导书撰写，可提交报告、设计说明、设计资料或作品。]

        [2. 采用 A4 纸，单面打印。]

        [3. 按课程教学大纲确定内容，可包括技术指标、方案比较与实现、调试及结论、设计体会、改进意见和参考文献。]
      }
      v(9pt)
      align(center,caption([课程设计报告]))
    }
    else {caption([二、#kind 报告]);align(center,text(meta.title,size:14pt,weight:"bold"))}
    if course {
      slots.body
      if slot("bibliography") not in (none,[]){heading(numbering:none)[参考文献];render-bib(slots.bibliography)}
      if slot("appendix")!=none{slots.appendix}
    }else{
      panel({
        slots.body
        if slot("bibliography") not in (none,[]){heading(numbering:none)[参考文献];render-bib(slots.bibliography)}
        if slot("appendix")!=none{slots.appendix}
      })
    }
  }
}
