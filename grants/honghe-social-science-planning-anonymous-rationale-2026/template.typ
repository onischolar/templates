#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
set page(paper:"a4",margin:(left:45.65pt,right:45.65pt,top:72.25pt,bottom:72pt),header:none,foreground:place(top+left,dx:225.7pt,dy:783.9pt,context text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))
set text(font:zh-serif,size:12pt,lang:"zh",fill:black,top-edge:12pt,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
set heading(numbering:"1.1")
show heading:set text(size:12pt,font:zh-sans)
show heading:set block(above:7pt,below:7pt,sticky:true)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>context {
show figure.caption:cap=>block(sticky:true,breakable:false,cap)
if it.placement==none and measure(block(width:493.2pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let val(k)=slots.at(k,default:[])
let has(k)=val(k) not in (none,[],[ ],"") and measure(block(width:493.2pt,val(k))).height > .1pt
let title=meta.at("title",default:"")
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
let items=(("basis","选题依据"),("body","研究内容"),("innovation","创新之处"),("research-base","研究基础"),("outcomes","预期成果"))
let blank=not refs and not items.any(x=>has(x.first()))
set document(title:if title in ("",none){"红河州第九次（2026年度）哲学社会科学规划课题论证活页"}else{title})
let line(h,v)=block(width:100%,height:h,above:0pt,below:0pt,v)
let record=table(columns:(63pt,57.9pt,63pt,78.8pt),rows:(30.9pt,),stroke:.75pt,inset:0pt,align:center+horizon,text(size:12pt)[申报编号],[],text(size:11pt)[项目类别],[])
let project-title=[#text(font:zh-sans)[课题名称：]#if title not in ("",none){title}]
let title-row=text(size:15pt,top-edge:15pt,project-title)
let drawing=[《红河州第九次（2026 年度）哲学社会科学规划课题论证》活页]
let hints=([本项目相对于已有研究的独到学术价值和应用价值等。],[本项目的研究对象、框架思路、重点难点、主要目标、研究计划及其可行性等。（框架思路要列出研究提纲或目录）],[在学术思想、学术观点、研究方法等方面的特色和创新。],[课题组负责人的学术简介、代表性研究等。（简略写）],[成果形式、使用去向及预期社会效益等。（简略写）],[开展本项目研究的主要中外参考文献。（简略写）])
let numer(i,n)=str(i+1)+".["+n+"]"
let narrative={
if blank {
for (i,h) in hints.enumerate() {
let name=if i==5{"参考文献"}else{items.at(i).last()}
if i==1 {
line(31.2pt,[#text(font:zh-fangsong,weight:"bold",numer(i,name))  #text(font:zh-fangsong)[本项目的研究对象、框架思路、重点难点、主要目标、研究计划及其可行性]])
line(31.2pt,pad(left:73.5pt,text(font:zh-fangsong)[等。（框架思路要列出研究提纲或目录）]))
} else {line(31.2pt,[#text(font:zh-fangsong,weight:"bold",numer(i,name))  #text(font:zh-fangsong,h)])}
}
} else {
for (i,(k,n)) in items.enumerate() {
block(width:100%,above:0pt,below:7pt,sticky:has(k),text(font:zh-fangsong,weight:"bold",numer(i,n)))
if has(k){val(k);parbreak()}
}
block(width:100%,above:0pt,below:7pt,sticky:refs,text(font:zh-fangsong,weight:"bold",numer(5,"参考文献")))
if refs{render-bib(val("bibliography"),size:12pt,leading:7pt,entry-spacing:7pt)}
}
}
place(top+left,dx:200.25pt,dy:24.35pt,record)
v(8.7pt)
line(91.4pt,pad(left:44.45pt,text(font:zh-fangsong,size:16pt,top-edge:16pt)[附件3]))
line(24.7pt,align(center,move(dx:-15.4pt,text(font:zh-sans,size:14pt,top-edge:14pt,drawing))))
let th=calc.max(31.7pt,measure(block(width:493.2pt,title-row)).height+11pt)
block(above:0pt,below:0pt,width:100%,height:th,sticky:true,inset:(x:5.45pt,top:8.2pt),stroke:.5pt,title-row)
block(above:0pt,below:0pt,width:100%,height:if blank{calc.max(430pt,521.4pt - (th - 31.7pt))}else{auto},breakable:not blank,inset:(x:5.45pt,top:23.8pt,bottom:9pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),{
{
set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
line(31.2pt,pad(left:21pt,[本表参照以下提纲撰写,要求逻辑清晰，主题突出，层次分明、内容翔实、排版规范。本表与《申请]))
line(if blank{61.4pt}else{27pt},[书》表二（第五页设计论证）内容一致，论证字数不超过3000 字。])
}
narrative
})
if blank{
pagebreak(weak:true)
block(width:100%,height:690pt,above:0pt,below:0pt,stroke:.5pt)
pagebreak(weak:true)
block(width:100%,height:144.5pt,above:0pt,below:0pt,stroke:.5pt)
}
v(11.5pt)
block(width:100%,above:0pt,below:0pt,breakable:false,{
set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
line(31.2pt,pad(left:18.95pt,[说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]))
line(31.2pt,pad(left:54.95pt,[2.课题名称要与《申请书》一致。右上角空框不用填写。]))
line(10.5pt,pad(left:54.95pt,[3.本表须用A3 纸双面印制中缝装订。正文请用合适字号行距排版，各级标题可用黑体字。]))
})
}
