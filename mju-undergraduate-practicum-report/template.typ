#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let p(k)=if m(k)==none{[]}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind")==true
  let names=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:""))}
  let exists(v)=v not in ([],none,"")
  let t=p("title")
  let label(x)=text(stroke:.7025pt+black,x)
  let row(k,v)=(label(k),table.cell(colspan:3,v))
  let date(k)=if exists(p(k)){p(k)}else{[　　年　　月　　日]}
  set document(title:t,author:names)
  set page(paper:"a4",margin:(top:72pt,bottom:54pt,left:73.25pt,right:68.25pt),header:none,footer:none)
  set text(font:zh-fangsong+latin-serif,size:14pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  v(70.1pt)
  align(center,text([闽江学院 #if exists(p("course")){p("course")}else{[　]} 课程实训报告/作业],size:16pt,stroke:.7975pt+black))
  v(32.4pt)
  let content=[
    #label([报告/作业内容：])
    #parbreak()
    #if exists(s("abstract")) {text([摘要：#s("abstract")]);parbreak()}
    #if exists(s("abstract-en")) {text([Abstract: #s("abstract-en")]);parbreak()}
    #s("body")
    #if exists(s("bibliography")) {
      v(8pt)
      text([参考文献])
      render-bib(s("bibliography"),size:10.5pt)
    }
    #if exists(s("appendix")) {
      v(8pt)
      text([附录])
      s("appendix")
    }
  ]
  table(columns:(108.5pt,138.6pt,74.75pt,1fr),stroke:0.48pt,inset:(x:6pt,y:9.1pt),align:center+horizon,
    ..if blind{()}else{(
      label([学院]),p("school"),label([年级]),p("cohort"),
      label([专业]),p("major"),label([班级]),p("class_name"),
      label([姓名]),names.join("、"),label([学号]),p("student_id"),
      ..row([任课老师],p("teacher")),
    )},
    ..row([实训时间],[#date("date_start") —— #date("date_end")]),
    ..row([报告/作业题目],t),
    table.cell(colspan:4,inset:(x:6pt,y:6pt),align:left+top,
      table(columns:(0pt,1fr),stroke:none,inset:0pt,align:left+top,block(height:245.8pt),content)),
    ..if blind{()}else{(
      table.cell(inset:(x:6pt,y:11.65pt),label([报告/作业成绩])),
      table.cell(colspan:3,[]),
    )})
}
