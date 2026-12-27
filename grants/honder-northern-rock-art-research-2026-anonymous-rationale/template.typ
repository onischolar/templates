#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
set page(paper:"a4",margin:(left:50.5pt,right:50.4pt,top:72pt,bottom:72pt),header:none)
set text(font:zh-serif,size:12pt,lang:"zh",fill:black,top-edge:12pt,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
set table(align:left+top)
set heading(numbering:"1.1")
show heading:set text(size:12pt,font:zh-sans)
show heading:set block(above:7pt,below:7pt,sticky:true)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>context {
show figure.caption:cap=>block(sticky:true,breakable:false,cap)
if it.placement==none and measure(block(width:483.6pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let val(k)=slots.at(k,default:[])
let has(k)=val(k) not in (none,[],[ ],"") and measure(block(width:483.6pt,val(k))).height > .1pt
let title=meta.at("title",default:"")
let no=meta.at("registration_code",default:"")
let sections=(("literature-review",[1.对本领域研究现状的认识。]),("body",[2.研究的主要内容、基本思路、研究方法。]),("fieldwork",[3.调研安排。]),("outline-innovation",[4.初步提纲和创新点。]),("prior-results",[5.主持人和主要成员已有相关成果。]),("schedule",[6.研究进度安排。]))
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
let blank=not refs and not sections.any(pair=>has(pair.first()))
set document(title:if title in (none,""){ "2026年度课题设计论证活页" }else{title})
let fixed-line(height,v)=block(width:100%,height:height,above:0pt,below:0pt,v)
let top-title(v)=align(center,text(font:zh-serif,size:16pt,top-edge:16pt,tracking:2pt,weight:"bold",v))
place(top+left,dx:324.3pt,dy:36.7pt,block(width:150.5pt,above:0pt,below:0pt,breakable:false,
text(size:10.5pt,top-edge:10.5pt,table(columns:(75pt,75.5pt),rows:(31.2pt,),stroke:1pt,inset:(x:3pt,y:2pt),align:center+horizon,[课题登记号],if no in ("",none){[]}else{no}))))
v(9.5pt)
fixed-line(86.3pt,pad(left:39.6pt,text(font:zh-fangsong,size:16pt,top-edge:16pt)[附件 2：]))
fixed-line(31.2pt,top-title([内蒙古自治区高校人文社会科学重点研究基地北方岩]))
fixed-line(31.2pt,top-title([画研究基地]))
fixed-line(84.65pt,top-title([2026 年度课题设计论证活页]))
let title-row=[#strong[课题名称：]#if title not in ("",none){title}]
let title-h=calc.max(31.7pt,measure(block(width:482pt,title-row)).height+16pt)
block(width:100%,height:title-h,above:0pt,below:0pt,sticky:true,inset:(x:5.45pt,top:9.6pt),stroke:.5pt,title-row)
let body={
if blank {for (i,pair) in sections.enumerate(){fixed-line(if i==5{12pt}else{43.2pt},pair.last())}}
else {
for (k,label) in sections {
block(above:0pt,below:7pt,sticky:has(k),label)
if has(k){val(k);parbreak()}
}
if refs {
block(above:7pt,below:7pt,sticky:true,[参考文献])
render-bib(val("bibliography"),size:12pt,leading:7pt,entry-spacing:7pt)
}
}
}
block(width:100%,height:if blank {calc.max(270pt,298.1pt-(title-h - 31.7pt))}else{auto},above:0pt,below:0pt,breakable:not blank,inset:(x:5.45pt,top:if blank{22.7pt}else{12pt},bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),body)
v(11.4pt)
let note-step=if blank{31.2pt}else{19pt}
block(width:100%,above:0pt,below:0pt,breakable:false,{
set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
fixed-line(note-step,pad(left:14.1pt,[说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]))
fixed-line(note-step,pad(left:50.1pt,[2.课题名称要与《申请书》完全一致。前期相关研究成果只填成果名称、成果形式（如论文、]))
fixed-line(note-step,pad(left:39.6pt,[专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位等。]申报人的前]))
fixed-line(10.5pt,pad(left:39.6pt,[期成果不列入参考文献。]))
})
}
