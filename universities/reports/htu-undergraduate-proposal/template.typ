#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let param(k)=meta.at(k,default:"")
  let priv(k)=if named {param(k)} else {""}
  let part(k)=slots.at(k,default:[])
  let skip()=pagebreak(weak:true)
  let rule=.55pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:62.6pt,y:62.8pt),numbering:none)
  set text(font:zh-serif+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:5pt,spacing:5pt)
  show heading:set text(font:zh-sans+latin-sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  let form(label,contents,min,blank:false)=block(stroke:(left:rule,right:rule,bottom:rule),width:100%,inset:(x:5pt,y:8pt),above:0pt,below:0pt,breakable:true,{
    block(above:0pt,below:6pt,[#label])
    contents
    if blank {v(min)}
  })
  {
    set text(font:zh-sans+latin-sans,size:14pt)
    v(15.15pt)
    align(center,image("university-name.png",alt:"河南师范大学校名",width:202.65pt))
    v(91pt)
    align(center,text(size:22pt,weight:"bold",[本科毕业论文（设计）开题报告]))
    v(114pt)
    for (label,val) in (([学　　院],param("college")),([专　　业],param("major")),([年　　级],param("grade")),([学生姓名],names.join("、")),([学　　号],priv("student_code")),([指导教师姓名],priv("advisor"))) {
      pad(left:99pt,block(width:312pt,above:0pt,below:0pt,{[#label  #val]}))
      v(31pt)
    }
    v(9pt)
    align(center,[填表时间：#if param("report_date")=="" {[　　 年　　月　　日]} else {[#param("report_date")]}])
  }
  skip()
  v(52pt)
  table(columns:(67pt,1fr),stroke:rule,inset:(x:9pt,y:8pt),align:left+horizon,
    table.cell(inset:(x:9pt,y:12pt))[拟选题目],[#meta.title])
  form([选题依据及研究意义],part("proposal-background"),322pt,blank:"proposal-background" not in slots)
  form([拟研究的主要内容和思路],slots.body,0pt)
  skip()
  line(length:100%,stroke:rule)
  form([研究的创新点及重、难点],part("proposal-innovation"),284pt,blank:"proposal-innovation" not in slots)
  form([研究进程安排],part("proposal-schedule"),220pt,blank:"proposal-schedule" not in slots)
  if slots.bibliography!=none or named {
    skip()
    line(length:100%,stroke:rule)
    form([主要参考文献],if slots.bibliography!=none {render-bib(slots.bibliography)},283pt,blank:slots.bibliography==none)
  }
  if named or "appendix" in slots {
    skip()
    line(length:100%,stroke:rule)
    form([其他说明],part("appendix"),98pt,blank:"appendix" not in slots)
    if named {
      form([指导教师意见],{
        part("advisor-opinion")
        if "advisor-opinion" not in slots {v(317pt)}
        align(right,block(width:232pt,breakable:false,[指导教师签名：#linebreak()#h(48pt)年　　月　　日]))
      },0pt)
    }
  }
}
