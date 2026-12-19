#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a => a.name)} else {()}
  let cn = latin-serif.slice(0,2) + zh-serif + latin-serif
  let kai = zh-kai + latin-serif
  let number(..a) = {
    let n=a.pos(); let k=n.last()
    if n.len()==1 { [#numbering("一",k)、] }
    else if n.len()==2 { [（#numbering("一",k)）] }
    else if n.len()==3 { [#k.] }
    else { [（#k）] }
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:20mm,y:20mm),numbering:"1",number-align:center+bottom)
  set text(font:cn,size:10.5pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:number)
  show heading: set text(font:cn,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(font:cn,size:16pt,meta.title))
  align(center,text(font:kai,size:26pt,weight:"bold")[开题报告])
  if named {
    align(center,text(size:12pt,weight:"bold")[
      班级（学号） #g("class_id") #h(1em) 姓名 #names.join("、")
      #linebreak()
      指导教师 #g("supervisor")
    ])
  }
  let item(a,data) = if data != none { heading(level:1)[#a]; data }
  item([综述],s("overview"))
  if s("research") != none or s("method") != none or s("timing") != none {
    item([研究内容],s("research"))
    item([实现方法及预期目标],s("method"))
    item([论文结构],s("planned-outline"))
    item([对进度的具体安排],s("timing"))
    if s("body") != none {slots.body}
  } else {slots.body}
  if slots.at("bib_entries",default:()).len()>0 {
    item([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt))
  }
  if s("appendix") != none {heading(numbering:none,outlined:false)[附录];slots.appendix}
  if named and g("review_pdf") != "" {
    pagebreak(weak:true)
    oni-embed-pdf-pages(g("review_pdf"))
  } else if named {
    v(8mm)
    block(breakable:true, inset:(y:4pt), {
      set par(first-line-indent:0pt)
      [指导教师：#h(1fr)年　　月　　日]
      v(2mm)
      if s("supervisor-review") != none { slots.at("supervisor-review") }
      [督导教师：#h(1fr)年　　月　　日]
      v(2mm)
      if s("secondary-review") != none { slots.at("secondary-review") }
      [领导小组审查意见：]
      if s("committee-review") != none { slots.at("committee-review") }
      align(right,[审查人签字：　　年　月　日])
    })
  }
}
