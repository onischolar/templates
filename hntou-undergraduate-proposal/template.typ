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
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:8pt,leading:8pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold"))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold")
  let gridtitle(t)=block(sticky:true,below:6pt,b(t))
  let framed(title,content,min-height)=block(width:100%,breakable:true,stroke:.5pt,inset:(x:5pt,y:6pt),above:0pt,below:0pt,{
    gridtitle(title)
    block(height:auto,{content; if content==[]{v(min-height)}})
  })
  set page(paper:"a4",margin:(x:29.85mm,y:25.5mm),header:none,numbering:"1",number-align:center+bottom,footer-descent:17%)
  set align(left)
  text([附件 4],size:10.5pt)
  v(48pt)
  align(center,text([海南热带海洋],size:26pt,font:zh-sans))
  v(23pt)
  align(center,text([毕业设计（论文）开题报告],size:22pt,font:zh-sans,weight:"bold"))
  v(18pt)
  align(center,text([（#if get("cohort")==""{[\_\_\_\_\_]}else{get("cohort")}届）],size:14pt))
  v(61pt)
  align(center,{
    set text(size:15pt)
    grid(columns:(122pt,78pt,135pt),stroke:none,rows:auto,
      inset:(x:5pt,y:6.4pt),
      b([学　　　院：]),grid.cell(colspan:2,field("school")),
      b([专　　　业：]),grid.cell(colspan:2,field("major")),
      b([学 生 姓 名：]),grid.cell(colspan:2,names.join("、")),
      b([班　　　级：]),field("student_class"),[#b([学号]) #field("student_id")],
      b([指导教师姓名：]),field("advisor"),[#b([职称]) #field("advisor_title")],
      ..(if get("second_advisor")!=""{(grid.cell([]),field("second_advisor"),[#b([职称]) #field("second_title")])}else{()}),
    )
  })
  v(1fr)
  align(center,text(if field("date")==""{[年　月　日]}else{field("date")},size:14pt))
  v(125pt)
  pagebreak()
  block(width:100%,stroke:.5pt,inset:5pt,below:0pt,[题目：#meta.title])
  framed([1. 结合选题任务情况，根据所查阅的文献资料，撰写 1000 字以上的文献综述。\ （附主要的参考文献）],{
    slot("review-of-literature")
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}
  },555pt)
  pagebreak()
  framed([2. 选题依据、主要研究内容、研究思路及方法。],slots.body,610pt)
  pagebreak()
  framed([3. 工作进度及具体安排。],slot("schedule"),200pt)
  if not blind{
    framed([4. 指导教师意见（对课题方案的可行性、深度、广度及工作量的意见）。],{
      slot("advisor-opinion"); v(100pt); align(right,[指导教师：　　　　　　 \ 年　　月　　日])
    },100pt)
    framed([专业意见],{
      slot("program-opinion"); v(90pt); align(right,[专业负责人：　　　　　\ 年　　月　　日])
    },90pt)
  }
  v(5pt)
  text(size:10.5pt)[说明：开题报告作为毕业设计（论文）答辩委员会对学生答辩资格审查的依据材料之一，此报告应在指导教师指导下，由学生填写，将作为毕业设计（论文）成绩考查的重要依据，经导师审查后签署意见生效。]
}
