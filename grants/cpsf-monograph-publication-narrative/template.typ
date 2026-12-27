#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:81.85pt,right:81.85pt,top:72pt,bottom:95pt),numbering:"1",footer-descent:24%)
  set text(font:zh-serif+latin-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt)
  let vfield(k)={let value=meta.at(k,default:""); if value==none {""}else{str(value)}}
  let content(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
  let blank=not ("body","book-contents","innovation").any(k=>has(content(k))) and (slots.at("bibliography", default: none) in (none, [], [ ]))
  let check(k,x)=box(width:10pt,height:10pt,baseline:1pt,stroke:.55pt,if vfield(k)==x {align(center+horizon,text(size:9pt)[✓])})
  let yn(k)=[是#check(k,"yes") #h(13pt)否#check(k,"no")]
  let group(k,title,height,tip:[],bib:false)=(
    table.cell(align:center+horizon,stroke:(right:.96pt,left:.48pt,top:.48pt,bottom:.48pt),breakable:true,title),
    table.cell(colspan:3,align:left+top,breakable:true,
      inset:(x:5.4pt,y:if has(content(k)){6pt}else{3pt}),[
      #{
       if blank {block(height:height - 6pt,tip)}
       else if has(content(k)){
        set par(first-line-indent: (amount: 24pt, all: true))
        show heading: set par(first-line-indent: 0pt)
        show table.cell: set par(first-line-indent: 0pt)
        show figure.caption: set par(first-line-indent: 0pt)
        content(k)
       }
       else {tip}
      }
      #if bib and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
    ])
  )
  show figure.where(kind:image): it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  table(columns:(65pt,123.7pt,121.45pt,121.45pt),stroke:.48pt,inset:(x:5.4pt,y:3pt),align:center+horizon,
    rows:(23.16pt,23.16pt,23.16pt,23.16pt,23.16pt,23.16pt,auto,auto,auto),
    table.cell(colspan:4,align:left+horizon,text(font:zh-sans,size:14pt)[四、专著基本信息]),
    [专著名称],table.cell(colspan:3,align:left+horizon,meta.title),
    [一级学科],vfield("primary_discipline"),[二级学科],vfield("secondary_discipline"),
    [字数],vfield("word_count"),[成稿时间],[#vfield("completed_year") 年 #vfield("completed_month") 月],
    [是否合著],yn("coauthored"),[是否外文],yn("foreign_language"),
    [关键词],table.cell(colspan:3,align:left+horizon,if has(vfield("keywords")){vfield("keywords")}else{[（限5个词）]}),
    ..group("body",[摘要],171.65pt,tip:[（限2000字）]),
    ..group("book-contents",[主要#linebreak()章节#linebreak()目录],156.15pt),
    ..group("innovation",[创新#linebreak()点与#linebreak()学术#linebreak()价值],62.75pt,bib:true))
}
