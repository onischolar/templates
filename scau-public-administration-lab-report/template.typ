#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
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
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:none,header:none,footer:none)
  v(24pt)
  align(center,text([实 验 报 告],size:22pt,font:zh-sans,weight:"bold"))
  v(55pt)
  block(below:21pt,text([#b([实验名称　])#meta.title],size:16pt))
  grid(columns:(1.2fr,1.05fr,1.1fr),[班级：#field("class_name")],[学号：#field("student_id")],[姓名：#names.join("、")])
  v(16pt)
  [实验时间：#if field("date")==""{[　年　　月　　日]}else{field("date")}　星期 #field("weekday")]
  v(31pt)
  if not blind{grid(columns:(.65fr,1.25fr,1.1fr),[得分：#field("score")],[批改时间：#field("reviewed")],[实验教师(签名)：]);v(47pt)}
  let q(t,c)={
    block(sticky:true,below:8pt,b(t))
    c
    if c==[]{v(35pt)}else{v(9pt)}
  }
  q([一、实验目的],slot("purpose"))
  q([二、实验环境],slot("environment"))
  q([三、实验内容],slots.body)
  q([四、实验步骤],slot("steps"))
  q([五、实验结果与讨论],slot("discussion"))
  q([六、实验心得与体会],slot("reflection"))
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
