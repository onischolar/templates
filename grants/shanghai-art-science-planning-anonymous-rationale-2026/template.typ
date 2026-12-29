#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
set page(paper:"a4",margin:(left:84.5pt,right:51.8pt,top:72.25pt,bottom:86.1pt),header:none,
foreground:pdf.artifact(place(top+left,dy:768.8pt,block(width:210mm,context align(center,move(dx:22.65pt,text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt,[第 #counter(page).display("1") 页 （活页）])))))))
set text(font:zh-serif,size:10.5pt,lang:"zh",fill:black,top-edge:10.5pt,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:false)
set table(align:left+top)
set heading(numbering:"1.1")
show heading:set text(size:10.5pt,font:zh-sans)
show heading:set block(above:7pt,below:7pt,sticky:true)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>context {
show figure.caption:cap=>block(sticky:true,breakable:false,cap)
if it.placement==none and measure(block(width:448.1pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let val(k)=slots.at(k,default:[])
let has(k)=val(k) not in (none,[],[ ],"") and measure(block(width:448.1pt,val(k))).height > .1pt
let t=meta.at("title",default:"")
let discipline=meta.at("discipline",default:"")
let code=meta.at("project_code",default:"")
let seq=meta.at("project_sequence",default:"")
let field(v)=if v in (none,""){[]}else{v}
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
let blank=not refs and not ("research-review","body","prior-results").any(k=>has(k))
set document(title:if t in (none,""){"项目设计论证活页"}else{t})
let grid(a,b,c,d,l,r)=table(columns:(l,r),rows:(31.2pt,31.2pt),stroke:1pt,inset:(x:3pt,y:3pt),align:center+horizon,a,b,c,d)
let left-table=grid([年度],[2026],[项目编号],field(code),77.4pt,90pt)
let right-table=grid([学科分类],field(discipline),[项目序号],field(seq),54pt,102.6pt)
place(top+left,dx:24.2pt,dy:40.35pt,left-table)
place(top+left,dx:245.6pt,dy:40.35pt,right-table)
let line(h,v)=block(width:100%,above:0pt,below:0pt,height:h,v)
let frames(h,v,breakable:false)=block(width:100%,height:h,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.45pt,top:if blank{6.3pt}else{8pt},bottom:8pt),breakable:breakable,v)
v(9.4pt)
line(126.7pt,pad(left:5.45pt,text(font:zh-fangsong,size:14pt,top-edge:14pt)[附件2]))
line(28.6pt,align(center,move(dx:-4.25pt,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[项目设计论证活页])))
let title-line=pad(left:5.45pt,[#text(font:zh-sans,size:14pt,top-edge:14pt,weight:"bold")[项目名称（须打印填写）]：#field(t)])
let title-height=calc.max(33.5pt,measure(block(width:459pt,title-line)).height+15pt)
block(width:100%,height:title-height,above:0pt,below:0pt,sticky:true,title-line)
let pre={
line(19.3pt,[1．本项目国内外研究现状述评及研究意义。2．研究的主要内容、基本思路和方法、重点难点、主要观])
line(19.3pt,[点及创新之处。3．项目负责人与所申报项目相关的前期研究成果，主要参考文献（两类限填20])
line(19.3pt,[项）。（请按此3 部分逐项填写，限3500 字）])
line(if blank{10.5pt}else{26pt},strong[注：本页填写时不得出现申请人姓名、所在单位及相关背景，否则一律以作废处理])
}
let data=(("research-review","1．研究现状及研究意义"),("body","2．研究内容、思路、方法及创新"),("prior-results","3．前期研究成果与主要参考文献"))
frames(if blank{calc.max(340pt,477.55pt-(title-height - 33.5pt))}else{auto},breakable:not blank,{
pre
if not blank {
for (k,h) in data{
block(above:0pt,below:8.8pt,sticky:has(k) or (k=="prior-results" and refs),strong(h))
if has(k){val(k);parbreak()}
if k=="prior-results" and refs {
block(above:8.8pt,below:8.8pt,sticky:true,strong[主要参考文献])
render-bib(val("bibliography"),size:10.5pt,leading:8.8pt,entry-spacing:8.8pt)
}
}
}
})
if blank {for i in range(3) {pagebreak(weak:true);v(8.2pt);frames(646.4pt,[])}}
}
