#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let p(k)=if named {meta.at(k,default:"")} else {""}
  let face=zh-serif+latin-serif
  let stroke=1pt
  let row(body)=block(width:100%,inset:(x:5.4pt,y:4pt),stroke:stroke,above:0pt,below:0pt,body)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:75.26pt,y:24mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:6pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  let raw=meta.at("cohort",default:"2027")
  let year=if raw=="" {"2027"} else {raw}
  align(center,text(font:zh-sans,size:16pt,weight:"bold",[湖南工学院#year 届毕业设计(论文)开题报告]))
  v(10pt)
  {
    set par(first-line-indent:0pt)
    table(columns:(54.85pt,57.85pt,37.5pt,72pt,33pt,78.1pt,32.9pt,78.55pt),stroke:stroke,align:center+horizon,inset:(x:5.4pt,y:4pt),
      [题　目],table.cell(colspan:7,meta.title),
      [学生姓名],names.join("、"),[班级],p("class_name"),[学号],p("student_code"),[专业],meta.at("major",default:""))
  }
  row({
    block(above:0pt,below:5pt,[提纲(开题报告2000字以上)：])
    slots.body
    if slots.bibliography!=none {render-bib(slots.bibliography)}
    if "appendix" in slots {slots.appendix}
  })
  if named {
    table(columns:(37.6pt,407.15pt),stroke:stroke,inset:(x:5.4pt,y:6pt),align:left+horizon,
      [指导教师批阅意见],{
        if "advisor-review" in slots {slots.at("advisor-review")} else {v(23pt)}
        block(breakable:false,align(right,[指导教师(签名)：　　　　　　　　　年　　月　　日]))
      })

  }
}
