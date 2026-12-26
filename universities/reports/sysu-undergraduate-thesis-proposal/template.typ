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
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.75mm),header:none,footer:none,numbering:none)
  align(center,text([本科生毕业论文（设计）开题报告],size:18pt,font:zh-sans,weight:"bold"))
  v(2pt)
  table(columns:(100pt,107pt,100pt,1fr),inset:(x:5.6pt,y:13pt),stroke:.5pt,align:left+horizon,
    b([学生姓名]),names.join("、"),b([学号]),field("student_id"),
    b([所在院系]),table.cell(colspan:3,field("school")),
    b([专　　业]),table.cell(colspan:3,field("major")),
    b([指导教师姓名]),field("advisor"),b([指导教师职称]),field("advisor_title"),
    b([指导教师单位]),table.cell(colspan:3,field("advisor_affiliation")),
    table.cell(colspan:4,[#b([毕业论文（设计）题目：])#meta.title]),
  )
  let framed(title,content,empty-space,prose:false)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.6pt,y:13pt),{
    block(sticky:true,below:12pt,b(title))
    if prose {
      set par(spacing:15.8pt)
      content
    } else {content}
    if content==[]{v(empty-space)}
  })
  pagebreak()
  framed([国内外关于本选题的研究现状、水平和发展趋势，选题研究的目的和意义等],slot("research-status"),390pt,prose:true)
  pagebreak()
  framed([选题研究的计划进度及可行性论述等],slots.body,306pt,prose:true)
  framed([毕业论文（设计）撰写提纲],slot("outline"),288pt,prose:true)
  pagebreak()
  framed([参考文献],if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}else{[]},288pt)
}
