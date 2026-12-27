#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show:oni-academic-defaults
  show std.heading: set text(size:14pt)
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(left:90.7pt,right:90.7pt,top:72pt,bottom:72pt))
 set text(font:zh-serif+latin-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
 set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
 let get(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
 let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let title(line)=block(width:100%,align(center,text(font:zh-serif,size:16pt,top-edge:16pt,weight:"bold",line)))
 let section(line)=text(font:zh-sans,weight:"bold",line)
 let pos(y,body)=place(top+left,dy:y - 72pt,body)
 let note=[注：在线申请书由基本信息表、报告正文、项目资金预算表和相关附件材料等部分构成。]
 let labels=(
  "一、立项依据","1. 项目的研究意义及科学依据","2. 国内外研究现状分析","3. 合作双方的互补性","4. 主要参考文献及出处","二、合作研究内容及合作研究方案",
  "1. 研究目标、内容及拟解决的关键问题；","2. 拟采取的研究方案、技术路线及可行性分析；","3. 合作方式：课题设置、研究重点及双方分工。",
  "三、合作基础","1. 双方优势、特色所在，与本项目有关的研究工作积累和已取得的研究工作成绩；","2. 已具备的实验条件，尚缺少的实验条件和拟解决的途径（包括利用其他机构实验条件的计划与落实情况）。",
  "四、合作方投入情况：匹配经费、仪器设备、关键技术等。")
 let labels-short=("body","background","complementarity","objectives","methods","cooperation","research-foundation","facilities","partner-contribution")
 let blank=not labels-short.any(k=>has(get(k))) and (slots.at("bibliography", default: none) in (none, [], [ ]))
 show figure.where(kind:image): it=>context{
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 if blank {
  pos(75.4pt,title("国际（地区）组织间合作研究项目"))
  pos(99.5pt,title("申请书报告正文撰写提纲"))
  for (i,y) in (153.6pt,197.7pt,241.7pt,285.8pt,329.8pt,373.9pt,417.9pt,462pt,506pt,550.1pt).enumerate() {
   pos(y,if i in (0,5,9) {section(labels.at(i))} else {labels.at(i)})
  }
  pos(594.1pt,text(tracking:-.45pt,[1. 双方优势、特色所在，与本项目有关的研究工作积累和已取得的研]))
  pos(640.9pt,[#h(16pt)究工作成绩；])
  pos(685pt,text(tracking:-.45pt,[2. 已具备的实验条件，尚缺少的实验条件和拟解决的途径（包括利用]))
  // The final continuation line is part of the same page; extend into the source's existing blank-free footer region.
  pos(731.8pt,[#h(16pt)其他机构实验条件的计划与落实情况）。])
  pagebreak()
  pos(81.3pt,section(labels.at(12)))
  pos(166.1pt,text(tracking:-.45pt,[注：在线申请书由基本信息表、报告正文、项目资金预算表和相关附]))
  pos(212.9pt,[件材料等部分构成。])
 } else {
  title("国际（地区）组织间合作研究项目")
  title("申请书报告正文撰写提纲")
  v(22pt)
  let prompt(i,k:none)={
   block(width:100%,sticky:true,above:12pt,below:14pt,if i in (0,5,9,12){section(labels.at(i))}else{labels.at(i)})
   if k!=none and has(get(k)){prose(get(k))}
   if i==4 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
  }
  for (i,k) in ((0,none),(1,"body"),(2,"background"),(3,"complementarity"),(4,none),(5,none),(6,"objectives"),(7,"methods"),(8,"cooperation"),(9,none),(10,"research-foundation"),(11,"facilities"),(12,"partner-contribution")) {prompt(i,k:k)}
  v(22pt); note
 }
}
