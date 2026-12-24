#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind == true
  let people = if blind {()} else {meta.authors}
  let field(k) = meta.at(k, default:"")
  let nonempty(x)=x!=none and x!="" and x!=[]
  let private(k)=if blind {""} else {field(k)}
  let title=meta.title
  let leader=if people.len()>0 {people.first().name} else {""}
  let names=people.map(a=>a.name).join("、")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:84.5pt,top:36pt,bottom:53pt),header:none,footer:none,numbering:none)
  set text(font:zh-sans,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  let positioned(label,z)=grid(columns:(80pt,234pt),align:left+bottom,gutter:0pt,
    text(size:16pt,label),
    block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),above:0pt,below:0pt,
      if nonempty(z) {text(size:16pt,z)} else {box(height:16pt)}))
  v(150pt)
  align(center,{
    set text(size:26pt,weight:"bold")
    block(text(str(field("cohort"))+" 年度"));v(24pt)
    block([“青年马克思主义者培养工程”]);v(24pt)
    block([寒假调研实践报告])
  })
  v(.55fr)
  pad(left:64.5pt,{
    positioned([调研题目：],title);v(19pt)
    positioned([团队名称：],private("team"));v(19pt)
    positioned([队长姓名：],leader);v(19pt)
    positioned([成员姓名：],names)
  })
  v(.45fr)
  block(width:100%,breakable:false,align(center,{
    text(size:16pt,[填表日期： #if nonempty(private("date")) {private("date")} else {[　　年　　月　　日]}])
    v(10pt);text(size:15pt,[中国石油大学（北京）克拉玛依校区])
  }))
  pagebreak(weak:true)
  let hrow(l,r,height:36.5pt)=(
    table.cell(align:center+horizon,{grid(columns:(0pt,1fr),align:center+horizon,box(height:height - 10pt),l)}),
    table.cell(align:left+horizon,r),
  )
  let textflow(z)={
    set text(font:zh-sans,size:14pt)
    set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
    z
  }
  let toc(k)=slots.at(k,default:[])
  let section(t,body)={
    block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:(x:6pt,y:12pt),sticky:true,align(center,strong(t)))
    block(width:100%,above:0pt,below:0pt,stroke:(x:.5pt,bottom:.5pt),inset:6pt,breakable:true,body)
  }
  show figure.where(kind:image):it=>block(above:20pt,below:20pt,it)
  show figure.where(kind:table):set block(above:10pt,below:10pt)
  v(14.5pt)
  table(columns:(89.5pt,1fr),inset:(x:2.6pt,y:5pt),stroke:.5pt,
    ..hrow([调研题目],title,height:40pt),
    ..hrow([指导教师],private("advisor"),height:40pt),
    ..hrow([调研实践地点],private("location")),
    ..hrow([调研时间],private("period")),
    table.cell(breakable:true,align:center+horizon,[调研内容概述]),
    table.cell(align:left+top,breakable:true,{
      if toc("overview")==[] {[（内容至少包括调查的背景、目的和重要性；团队分工。不少于1000字。）]}
      else {textflow(toc("overview"))}
      // Keep the official blank writing box only when the field is empty.
      if toc("overview")==[] {v(510pt)}
    }))
  pagebreak(weak:true)
  set heading(numbering:"1.1")
  show heading: it=>block(sticky:true,above:10pt,below:8pt,strong(it.body))
  section([最终成果简介],{
    textflow(slots.body)
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      v(13pt);strong[参考文献];parbreak();render-bib(slots.bibliography)
    }
    if toc("appendix")!=[] {
      v(13pt);strong[附录];parbreak();textflow(toc("appendix"))
    }
    if not blind and toc("acknowledgements")!=[] {
      v(13pt);strong[致谢];parbreak();textflow(toc("acknowledgements"))
    }
  })
  if toc("photos")!=[] or not blind {
    pagebreak(weak:true)
    section([参加实践活动照片],{
      if toc("photos")==[] {[（不少于2张，可附页）];v(470pt)}
      else {toc("photos")}
    })
    if not blind {
      block(width:100%,above:0pt,below:0pt,breakable:false,
        table(columns:(93pt,1fr),inset:4pt,stroke:.5pt,
          table.cell(align:center+horizon,[指导教师意见]),
          block(inset:(y:8pt),width:100%,{
            if toc("advisor-note")!=[] {toc("advisor-note")} else {v(52pt)}
            align(center,[指导教师（签字）：　　　　#linebreak()　　年　　月　　日])
          })))
    }
  }
}
