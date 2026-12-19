#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let face=zh-serif+latin-serif
  let field(k,v)=[#k：#v]
  let sec(t,k)={
    block(above:11pt,below:6pt,text(size:13.5pt,t))
    if k in slots {slots.at(k)}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:42.5mm,left:24.5mm,right:32.5mm,bottom:28mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:6pt,below:5pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  align(center,image("assets/official-report-title.png",width:287pt,alt:"江西中医药大学实验报告"))
  v(16pt)
  {
    set text(size:13.5pt)
    set par(first-line-indent:0pt)
    grid(columns:(1.52fr,1.03fr,1fr,.65fr), column-gutter:5pt,
      field("课程名称",g("course")),field("姓名",names.join("、")),field("学号",p("student_code")),field("班级",p("class_name")))
    v(12pt)
    grid(columns:(1.52fr,1.03fr,1.65fr),column-gutter:5pt,
      field("实验室名称",g("laboratory")),field("实验地点",g("lab_location")),field("实验小组成员或组号",p("group")))
    v(12pt)
    grid(columns:(2.6fr,1.6fr),column-gutter:5pt,
      field("实验项目名称",meta.title),field("实验学时",g("hours")))
  }
  v(7pt)
  line(length:100%,stroke:.5pt)
  sec([一、　实验原理],"lab-theory")
  sec([二、　实验目的],"lab-aim")
  sec([三、　主要仪器设备],"lab-equipment")
  sec([四、　实验内容],"body")
  sec([五、　注意事项],"lab-precautions")
  sec([六、　实验数据分析及结果],"lab-results")
  sec([七、　问题讨论或心得体会],"lab-discussion")
  if slots.bibliography!=none {render-bib(slots.bibliography)}
  if "appendix" in slots {slots.appendix}
  if named {
    v(1fr)
    block(breakable:false,align(right,block(width:54mm,{
      set par(first-line-indent:0pt)
      set text(size:11pt)
      [教师评阅：]
      if "teacher-review" in slots {slots.at("teacher-review")}
      v(8pt)
      [签　　名：]
      v(8pt)
      [日　　期：]
    })))
  }
}
