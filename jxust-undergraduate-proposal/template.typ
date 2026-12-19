#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let info(k)=if named {get(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let titleline(label)=block(sticky:true,text(font:hei,size:14pt,weight:"bold",label))
  let blank-when-empty(k,len)=if k in slots {s(k)} else {v(len)}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:90pt,top:85pt,bottom:60pt),header:none,footer:none)
  set text(font:song,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:(amount:2em,all:true),justify:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:7pt)
  show heading:set text(font:hei,size:12pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt)
    align(center,text(font:hei,size:18pt,weight:"bold",[江西理工大学#if get("school")=="" { [　　] } else { [#get("school")] }学院#if get("cohort")=="" { [　　] } else { [#get("cohort")] }届]))
    v(22pt)
    align(center,text(font:hei,size:22pt,weight:"bold",[本 科 毕 业 论 文（设计）开 题 报 告]))
    v(32pt)
    block(inset:(left:24pt),grid(columns:(96pt,1fr,98pt),gutter:6pt,
      text(font:hei,weight:"bold",[学号：#info("student_code")]),
      text(font:hei,weight:"bold",[姓名：#names.join("、")]),
      text(font:hei,weight:"bold",[班级：#info("class_name")])))
    v(9pt)
    line(length:100%,stroke:4pt)
    v(9pt)
    titleline([题　目：#meta.title])
    v(10pt)
    titleline([专题题目：#get("special_title")])
    v(10pt)
  }
  titleline([本课题来源及研究现状：])
  blank-when-empty("proposal-background",65pt)
  titleline([课题研究目标、内容、方法和手段：])
  slots.body
  titleline([论文（设计）提纲及进度安排：])
  blank-when-empty("proposal-outline",91pt)
  titleline([主要参考文献和书目：])
  if slots.bibliography!=none {render-bib(slots.bibliography)} else {v(106pt)}
  if "appendix" in slots {slots.appendix}
  if named {
    titleline([指导教师审核意见：])
    s("advisor-opinion")
    if "advisor-opinion" not in slots {v(38pt)}
    block(breakable:false,text(font:hei,size:12pt,weight:"bold",align(right,[指导教师（签字）：　　　　年　　月　　日])))
  }
}
