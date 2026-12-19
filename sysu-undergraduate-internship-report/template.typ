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
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.75mm),numbering:none,header:none,footer:none)
  v(67pt)
  align(center,image("official-wordmark.png",width:170pt))
  v(78pt)
  align(center,text([本科生实习报告书],font:zh-serif,size:22pt))
  v(102pt)
  let fill(body)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),body)
  {
    set text(size:14pt)
    set par(justify:false)
    block(width:326pt,grid(columns:(78pt,1fr),row-gutter:13pt,align:left,
      [院系专业],fill(field("program")),
      [年级班级],fill(field("class_name")),
      [姓　　名],fill(names.join("、")),
      [学　　号],fill(field("student_id")),
      [实习单位],fill(field("company")),
      [实习时间],grid(columns:(1fr,21pt,1fr),fill(field("from")),[至],fill(field("until"))),
      [指导老师],fill(field("advisor")),
    ))
  }
  v(1fr)
  align(center,text(if field("date")==""{[年　　月　　日]}else{field("date")},size:12pt))
  v(57pt)
  pagebreak()
  v(14pt)
  block(width:100%,stroke:.5pt,above:0pt,below:0pt,inset:5pt,align(center,text([实　　习　　报　　告],size:22pt)))
  block(width:100%,breakable:true,stroke:.5pt,above:0pt,below:0pt,inset:6pt,{
    let item(t,c)={block(sticky:true,below:5pt,b(t));c}
    item([1、实习目的与任务],slot("purpose"))
    item([2、实习步骤与内容],slots.body)
    item([3、对本次实习的理解与收获],slot("gains"))
    item([4、存在的问题及总结],slot("reflection"))
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:11pt,leading:6pt,entry-spacing:6pt)}
    if not blind{v(32pt);align(right,[签字：　　　　　　 \ 年　　月　　日])}
  })
  if not blind{
    pagebreak()
    let review(head,body,note)=block(above:0pt,below:0pt,grid(columns:(27pt,1fr),stroke:.5pt,align:top,
      align(center+horizon,stack(dir:ttb,spacing:4pt,..head.clusters())),pad(7pt,{
        body;v(170pt);align(right,note)
      })))
    review("实习指导老师评语",slot("advisor-opinion"),[成绩评定：#field("grade")\ 指导老师签名：　　　　　　 \ 年　　月　　日])
    review("院系意见",slot("department-opinion"),[主管教学领导签名（签章）：　　　　　　　　 \ 年　　月　　日])
  }
}
