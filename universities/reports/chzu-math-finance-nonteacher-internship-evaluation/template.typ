#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(x=>x.name)}else {()}
  let val(k)={
    let v=meta.at(k,default:none)
    if not named or v==none {""}else {str(v)}
  }
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:65.5pt,right:65.5pt,top:68.3pt,bottom:59pt),header:none,footer:context align(center,text(font:latin-serif,size:9pt,str(here().page()))),footer-descent:1%)
  set text(font:zh-fangsong,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:false)
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  let c=table.cell
  let line=0.48pt
  let vertical(t,step:18pt)=stack(dir:ttb,spacing:step - 12pt,..t.clusters().map(ch=>align(center,ch)))
  let instructions(lines,small:true)=block(inset:(left:5.4pt,top:1.3pt),align(top+left,text(size:if small {10.5pt}else {12pt},top-edge:if small {10.5pt}else {12pt},{set par(leading:5.1pt,spacing:5.1pt); lines.join(linebreak())})))
  let narrative(title,h,content,small:true)=table(
    columns:(83.5pt,380.8pt),rows:(h,),stroke:line,inset:(x:0pt,top:0pt,bottom:6pt),
    c(align:center+horizon,vertical(title)),
    c(align:left+top,instructions(content,small:small))
  )
  align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt,[数学与金融学院毕业实习总结鉴定表]))
  v(1pt)
  align(center,text(font:zh-serif,size:10.5pt,top-edge:10.5pt,[（本表双面打印手写）]))
  v(-1.3pt)
  let identity(s)=stack(dir:ttb,spacing:0pt,block(inset:(x:3.5pt,y:2pt),above:0pt,below:0pt,s))
  let line-label(t,h)=block(height:h,align(horizon,move(dy:-1.7pt,t)))
  let words=authors.join("、")
  let front=table(columns:(83.5pt,53pt,78.3pt,109.7pt,84.1pt,55.7pt),align:center+horizon,stroke:line,inset:(x:0pt,top:0pt,bottom:6pt),
    line-label([姓名],24pt),identity(words),[专　业],identity(val("major")),[班　级],identity(val("class_name")),
    line-label([学号],24pt),identity(val("student_id")),[实习单位],identity(val("internship_unit")),[实习期间],identity(val("internship_period")),
    line-label([校内指导教师],35.5pt),c(colspan:2,identity(val("tutor_in"))),[实习单位指导教师],c(colspan:2,identity(val("tutor_out")))
  )
  context {
    let used=measure(front).height
    front
    v(-6pt)
    narrative("实习单位及实习岗位介绍",calc.max(120pt,645.1pt - used),("要求详略得当，突出重点，着重介绍实习单位和实习岗位的情况。",))
  }
  pagebreak()
  narrative("实习内容及过程",685.1pt,("要求内容详实、层次清楚；侧重实际动手能力和技能的培养、锻炼和提高，但","切忌记账式或日记式的简单罗列。（包括实习目的、意义、时间、地点、实习","任务，在实习中从事了哪些具体工作等）。"))
  pagebreak()
  narrative("实习总结及体会",677.3pt,("着重写出对实习内容的总结、体会和收获，特别是自己所学的专业理论与实践的","差距和今后应努力的方向，并结合自己现有的专业知识，谈谈在实习单位或实习","岗位工作中存在的问题和不足，给出解决方案。"))
  pagebreak()
  narrative("实习总结及体会",685.2pt,("（续上页）",),small:false)
  pagebreak()
  let signature(t,extra:none)=align(right+bottom,block(inset:(right:22pt,bottom:3pt),stack(dir:ttb,spacing:3.6pt,align(left+bottom,t),if extra!=none {align(right,extra)},[年　　　月　　　日])))
  let rating(label,comment,sign,score:"成绩得分",extra:none)=(
    c(rowspan:2,vertical(label,step:12pt)),score,[],[等级],[],
    comment,c(colspan:3,align:right+bottom,signature(sign,extra:extra))
  )
  let square=box(width:9pt,height:9pt,stroke:0.7pt,baseline:8pt,[])
  table(columns:(66pt,87.4pt,97.2pt,97.3pt,116.4pt),align:center+horizon,inset:(x:0pt,top:0pt,bottom:6pt),stroke:line,
    rows:(28.4pt,94.1pt,28.4pt,96.3pt,28.4pt,94.1pt,31.2pt,94.1pt,28.4pt,24.4pt,101.9pt),
    ..rating("实习单位导师评价",[导师评语],[校外导师签名：]),
    ..rating("实习单位评价",[实习单位#linebreak()评语],[实习单位盖章：]),
    ..rating("校内指导教师评价",[教师评语],[校内导师签名：]),
    ..rating("实习答辩评价",[答辩组评语],[答辩小组组长签名：],score:"成绩分"),
    [材料齐全性],c(colspan:2,[材料是否齐全　#square 是　 #square 否]),[实验室主任签名],[],
    ..rating("实习总体评价",[总体评语],[分管副院长审查签名：],extra:[学院盖章：])
  )
  block(inset:(left:5.4pt,right:0pt),above:0pt,below:0pt,text(size:10.5pt,top-edge:10.5pt,tracking:-0.10pt,[
    #set par(leading:3.15pt,spacing:3.15pt,first-line-indent:(amount:21pt,all:true),justify:false)
    #h(21pt)注：毕业实习成绩与等级的对应关系：90–100 分“优秀”；80–89 分“良好”；70–79 分“中等”；
    #linebreak()
    60–69 分“及格”；0–59 分“不及格”。总体评价由校内导师根据过程性考核、终结性考核比例计算
    #linebreak()
    填写（优秀率不超过30%）。实习总评成绩=40%×实习平时成绩+60%×实习答辩成绩。实习平时成绩
    #linebreak()
    =25%×校外导师成绩+25%×实习单位成绩+50%校内导师成绩。
  ]))
  let b=slots.at("body",default:none)
  let ap=slots.at("appendix",default:none)
  let bib=slots.at("bib_entries",default:())
  if b!=none or ap!=none or bib.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    set page(margin:(left:65.5pt,right:65.5pt,top:68.3pt,bottom:80pt),footer-descent:28%)
    set text(font:zh-serif)
    b
    slots.at("bib_manual", default: none);if bib.len()>0 {oni-bib-default(entries:bib)}
    ap
  }
}
