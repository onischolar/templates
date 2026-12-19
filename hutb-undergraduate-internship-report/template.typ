#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let ns=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if named {get(k)} else {""}
  let intro=get("report_kind")=="orientation"
  let mode=if intro {[认知实习报告]} else {[毕业实习报告]}
  let graphic=if intro {"school-orientation.png"} else {"school-graduation.png"}
  let next()=pagebreak(weak:true)
  let f=zh-serif+latin-serif
  let header=align(center,text(font:f,size:10.5pt,if intro {[湖南工商大学习报告]} else {[湖南工商大学实习报告]}))
  let footer=context align(center,text(font:f,size:10.5pt,
    [第 #counter(page).get().first() 页　共 #counter(page).final().first() 页]))
  let field(label,val)=grid(columns:(78pt,1fr),align:(center+top,center+top),text(font:zh-sans,weight:"bold",label),
    block(width:100%,stroke:(bottom:(paint:black,thickness:.45pt,dash:"dotted")),inset:(bottom:2pt),[#val]))
  let hnum=(..n)=>{
    let a=n.pos()
    if a.len()==1 {numbering("一、",a.first())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else {numbering("1.1",..a)}
  }
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm),numbering:none,header-ascent:9mm,footer-descent:9mm)
  set text(font:f,size:14pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true))
  show heading:set text(font:zh-sans,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:2em)
  show heading:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  {
    set par(first-line-indent:0pt,justify:false)
    set page(margin:(top:70pt,bottom:55pt,x:90pt))
    v(if intro {2pt} else {28pt})
    align(center,image(graphic,width:292.65pt))
    v(if intro {81pt} else {64pt})
    align(center,text(font:zh-sans,size:56pt,weight:"bold",mode))
    v(if intro {166pt} else {136pt})
    align(center,block(width:305pt,{
      for (k,vv) in (([题　　目],meta.title),([学生姓名],ns.join("、")),([学　　号],priv("student_code")),([学　　院],get("college")),
        ([专业班级],get("major_class")),([指导教师],priv("advisor")),([职　　称],priv("advisor_title"))) {
        field(k,vv);v(6pt)
      }
    }))
    v(if intro {51pt} else {24pt})
    align(center,if get("date")!="" {[#get("date")]} else {[年　　月]})
  }
  next()
  set page(header:header,footer:footer,numbering:"1")
  counter(page).update(1)
  v(43pt)
  align(center,text(font:f,size:18pt,meta.title))
  v(16pt)
  {
    set heading(numbering:hnum)
    slots.body
  }
  if slots.bibliography!=none {
    next()
    align(center,text(font:zh-sans,size:16pt,[参考文献]))
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {next();slots.appendix}
  if named {
    next()
    align(center,text(font:zh-sans,size:16pt,weight:"bold",[湖南工商大学#mode#[]评审表]))
    v(15pt)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,spacing:5pt,leading:5pt)
    table(columns:(36pt,1fr,35pt,1.45fr,58pt,1fr),stroke:.45pt,inset:7pt,
      table.cell(rowspan:2)[姓名],table.cell(rowspan:2)[#ns.join("、")],
      table.cell(rowspan:2)[学院],table.cell(rowspan:2)[#get("college")],
      [学号],[#priv("student_code")], [专业班级],[#get("major_class")],
      [题目],table.cell(colspan:5)[#meta.title],
      [评审意见],table.cell(colspan:5)[#slots.at("advisor-opinion",default:v(175pt))],
      [评审成绩],table.cell(colspan:5)[#priv("rating")],
      table.cell(colspan:6)[指导教师签名　　　　　　　 职称 #priv("advisor_title")　　　　　 时间 #get("review_date")]
    )
  }
}
