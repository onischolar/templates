#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let v0(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let title=if v0("project_title")!="" {v0("project_title")} else {v0("title")}
  set document(title:title,author:())
  set page(paper:"a4",margin:(left:71.1pt,right:70.08pt,top:56.7pt,bottom:78pt),background:context{place(top+left,dy:779.5pt,box(width:595.28pt,align(center,text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,str(counter(page).get().first())))))})
  set text(font:latin-serif.slice(0,2)+zh-fangsong,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:8.9pt,spacing:8.9pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image): it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let lbl(it)=table.cell(align:center+horizon,breakable:true,inset:(x:1pt,y:5pt),it)
  let val(it,min,w)=table.cell(align:top+left,breakable:true,[#it#context { let m=measure(it,width:w); if m.height < min {v(min - m.height,weak:false)} }])
  let content=[#s("body")#if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:8.9pt,below:0pt,sticky:true)[参考文献];render-bib(s("bibliography"))}]
  block(above:0pt,below:0pt,sticky:true,inset:(left:14.1pt,top:6pt,bottom:20.5pt),text(font:zh-kai,size:12pt)[三、拟开展的研究计划])
  table(columns:(91.75pt,362.35pt),stroke:.75pt,inset:(x:5.5pt,y:5pt),
    lbl(text(weight:"bold",stroke:.15pt)[研究计划名称]),val(title,24.7pt,351.35pt),
    lbl([研究计划摘要 #linebreak()（限 500 字）]),val(s("abstract"),94.85pt,351.35pt),
    lbl([研究计划主要内 #linebreak()容 #linebreak()（限 2000 字）]),val(content,493.3pt,351.35pt))
  pagebreak(weak:true)
  set page(margin:(left:66.7pt,right:75.23pt,top:56.7pt,bottom:78pt))
  table(columns:(89.2pt,364.15pt),stroke:.75pt,inset:(x:5.5pt,y:5pt),
    lbl([研究基础 #linebreak()（限 500 字）]),val(s("research-basis"),322.4pt,353.15pt),
    lbl([研究内容的特色 #linebreak()与创新性 #linebreak()（限 500 字）]),val(s("innovation"),315.35pt,353.15pt))
  pagebreak(weak:true)
  table(columns:(89.2pt,364.15pt),stroke:.75pt,inset:(x:5.5pt,y:5pt),
    lbl([研究内容对所属 #linebreak()领域研究或技术 #linebreak()发展的推动作用 #linebreak()（限 500 字）]),val(s("impact"),286.95pt,353.15pt))
}
