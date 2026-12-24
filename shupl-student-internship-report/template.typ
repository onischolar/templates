#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let val(k)=if named {meta.at(k,default:"")} else {""}
  let s(k)=slots.at(k,default:none)
  let face=zh-serif+latin-serif
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.7mm,top:25.4mm,bottom:25mm),header:none,footer-descent:15pt,
    footer:context align(center,text(font:latin-serif,size:12pt,counter(page).display("1"))))
  set text(font:face,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:11.5pt,spacing:11.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:7pt,below:4pt,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure(supplement:[图])
  let line(body)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),body)
  let panel(body)=block(width:100%,stroke:.6pt,inset:6pt,above:0pt,below:0pt,breakable:true,body)
  {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    v(75pt)
    align(center,text(font:zh-kai,weight:"bold",size:36pt,[上 海 政 法 学 院]))
    v(66pt)
    align(center,text(font:zh-kai,weight:"bold",size:26pt,[学 生 实 习 总 结]))
    v(199pt)
    text(size:16pt,font:zh-kai,grid(columns:(133pt,1fr),column-gutter:4pt,row-gutter:21pt,align:(left+horizon,left+horizon),
      [实习类别],line(val("placement_type")),[实习单位],line(val("employer")),
      [实习时间],line(if val("placement_dates")==""{[　　年　月　日——　　年　月　日]}else{val("placement_dates")}),[学院、专业、班级],line(val("academic_group")),
      [学生姓名],line(grid(columns:(1.5fr,auto,75pt),column-gutter:4pt,names.join("、"),[学号],val("student_id"))),
      [带队教师],line(val("teacher"))))
  }
  if s("body")!=none {
    pagebreak(weak:true)
    panel({
      v(35pt);align(center,text(size:18pt,weight:"bold",[实习总结]))
      v(7pt)
      align(center,text(size:12pt,weight:"bold",meta.title))
      v(7pt)
      [实习类别请查阅《上海政法学院本科人才培养方案》。]

      [本人是否按照学校相关规定参加本次实践教学活动；在参加本次实践教学过程中遇到的问题、收获及自我评价；对今年的实践教学方式和学校实践教学工作安排有何意见和建议。]

      slots.body
      if s("bibliography") not in (none,[]) {heading(numbering:none)[参考文献];render-bib(slots.bibliography)}
      if s("appendix")!=none {slots.appendix}
      if named {block(breakable:false,align(right,[(不够另附)　　　　签名：　　　　　　　\ 年　　　　月　　　　日]))}
    })
    if named {
      pagebreak(weak:true)
      panel([
        注意事项：

        1. 学生填写本表要认真仔细，字体工整清晰，不得留有缺项；

        2. 本表可以复印。实习总结文字不得抄袭或从网上下载。如需另附纸张，请注意纸张规格保持一致，并粘贴好；

        3. 此表以班级为单位收交，各二级学院汇总后保存。
      ])
      table(columns:(.8fr,1.1fr,1fr,1fr),stroke:.6pt,align:center+horizon,inset:5pt,
       [考勤记录],[病事假　　　天],[缺勤　　　天],[实际　　　天])
      panel({
        set par(first-line-indent:0pt)
        grid(columns:(1.2fr,1fr),row-gutter:3pt,
           [学生对待实习态度：],[认真 □　一般 □　较差 □],
           [学生专业知识水平：],[高 □　一般 □　低 □],
           [学生实际动手能力：],[强 □　一般 □　弱 □],
           [工作责任心和团队精神：],[强 □　一般 □　弱 □])
        v(6pt); [实习单位评语：]; s("employer-assessment");v(32pt)
        [实习带队教师（签名）：　　　　实习单位公章：]
        align(right,[年　　　　月　　　　日])
        [注：请实习单位的老师撰写评语并在实习表现分数一栏内打分。]
      })
      panel({[二级学院带队教师评语：];s("school-assessment");v(33pt)})
      table(columns:(1fr,1fr,1fr,1.55fr),stroke:.6pt,align:center+horizon,inset:5pt,
       [实习表现分数\ （满分60分）],[实习总结分数\ （满分20分）],[实习日记分数\ （满分20分）],table.cell(rowspan:2,[带队教师（签名）：\ 年　月　日]),
       [],[],[],
       table.cell(colspan:4,[学院规定时间内交所在学院的带队教师，由二级学院审核签章。]),
       [实习成绩总分\ （百分制）],[],table.cell(colspan:2,[二级学院签章：]))
    }
  }
}
