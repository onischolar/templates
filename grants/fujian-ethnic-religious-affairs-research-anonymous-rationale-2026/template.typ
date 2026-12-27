#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
set page(paper:"a4",margin:(left:54pt,right:37.3pt,top:72.25pt,bottom:72pt),header:none)
set text(font:zh-fangsong,size:14pt,lang:"zh",fill:black,top-edge:14pt,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
set table(align:left+top)
set heading(numbering:"1.1")
show heading:set text(size:14pt,font:zh-sans)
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
let date=meta.at("project_year",default:"")
let no=meta.at("project_number",default:"")
let cat=meta.at("project_category",default:"")
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
let blank=not refs and not ("research-review","body","lead-results","team-results").any(k=>has(k))
let cell(v)=if v in ("",none){[]}else{v}
set document(title:if title in (none,""){"福建省民族与宗教事务厅科研项目《课题论证》活页"}else{title})
let line(h,v)=block(width:100%,height:h,above:0pt,below:0pt,v)
let sans(v,size:16pt)=text(font:zh-sans,size:size,top-edge:size,v)
let rubric=([1．本课题国内外研究现状述评及研究意义。],[2．本课题研究的主要内容、基本思路、研究方法、重点难点、基本观点和创新之处。],[3．前期相关研究成果和主要参考文献。])
let project-title=[#sans([课题名称：],size:15pt)#cell(title)]
let write={
if not blank {
for (i,k) in ("research-review","body").enumerate(){
block(above:0pt,below:7pt,sticky:has(k),sans(rubric.at(i),size:14pt))
if has(k){val(k);parbreak()}
}
block(above:0pt,below:7pt,sticky:has("lead-results") or has("team-results") or refs,sans(rubric.last(),size:14pt))
for (k,l) in (("lead-results","课题负责人前期成果"),("team-results","课题参加者前期成果")){
if has(k) {block(above:0pt,below:7pt,sticky:true,strong(l));val(k);parbreak()}
}
if refs {block(above:7pt,below:7pt,sticky:true,sans([主要参考文献],size:14pt));render-bib(val("bibliography"),size:14pt,leading:7pt,entry-spacing:7pt)}
}
}
let grid=table(columns:(69.5pt,109.3pt),rows:(32.2pt,32.2pt,32.2pt),align:center+horizon,stroke:1pt,inset:(x:4pt,y:2pt),[年 度],cell(date),[编 号],cell(no),[项目类别],cell(cat))
v(8.5pt)
line(22.95pt,pad(left:36.1pt,sans([附件2])))
line(96.6pt,align(left,pad(left:20.5pt,block(width:178.8pt,text(font:zh-serif,size:10.5pt,top-edge:10.5pt,grid)))))
v(47.1pt)
line(31.65pt,pad(left:36.1pt,text(font:zh-serif,weight:"bold",size:18pt,top-edge:18pt)[福建省民族与宗教事务厅科研项目《课题论证》活页]))
let measured-title=measure(block(width:493.2pt,project-title)).height
let th=if measured-title>18pt{measured-title+26pt}else{31.7pt}
block(width:100%,height:if title in (none,""){31.7pt}else{auto},above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:8pt,bottom:8pt),stroke:.5pt,project-title)
block(width:100%,height:if blank {calc.max(380pt,437.3pt - (th - 31.7pt))}else{auto},above:0pt,below:0pt,breakable:not blank,inset:(x:5.5pt,top:11.5pt,bottom:8pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),{
{
set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
line(31.2pt,pad(left:21pt,[#sans([1．],size:10.5pt)本课题国内外研究现状述评及研究意义。2．本课题研究的主要内容、基本思路、研究方法、重点]))
line(if blank{10.5pt}else{24pt},[难点、基本观点和创新之处。3．前期相关研究成果和主要参考文献。限5000 字以内。])
}
write
if not blank {v(12pt);sans([（可加页）],size:10.5pt)}
})
let note-step=if blank{31.2pt}else{19pt}
let note(v)=line(note-step,text(font:zh-kai,size:10.5pt,top-edge:10.5pt,v))
let first-notes={
note([说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。])
line(if blank{10.5pt}else{note-step},text(font:zh-kai,size:10.5pt,top-edge:10.5pt)[2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如])
}
let last-notes={
note([论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社]])
note([#strong[名称、发表时间或刊期]等。与本课题无关的成果、承担的各类项目等不能作为前期成果填写。课题负])
note([责人和参加者的成果分开填写，合作者注明作者排序。成果名称、成果形式等须与《申请书》一致。])
note([申请人的前期成果不列入参考文献。])
note([3.本表须用A3 纸双面印制。请用合适的字体字号（如4 号仿宋）和行距排版。])
}
if blank {
pagebreak(weak:true)
block(width:100%,height:62.9pt,above:0pt,below:0pt,stroke:.5pt)
block(width:100%,height:562.1pt,above:0pt,below:0pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:542.5pt),sans([（可加页）],size:10.5pt))
v(11.5pt)
first-notes
pagebreak(weak:true)
v(11.5pt)
last-notes
} else {
v(11.5pt)
block(width:100%,above:0pt,below:0pt,breakable:false,{first-notes;last-notes})
}
}
