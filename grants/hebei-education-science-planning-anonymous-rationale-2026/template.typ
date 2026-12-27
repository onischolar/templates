#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
set page(paper:"a4",margin:(left:66.9pt,right:61.2pt,top:42.5pt,bottom:46.75pt),header:none)
set text(font:zh-serif,size:10.5pt,lang:"zh",fill:black,top-edge:10.5pt,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
set table(align:left+top)
set heading(numbering:"1.1")
show heading:set text(size:10.5pt,font:zh-sans)
show heading:set block(above:7pt,below:7pt,sticky:true)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>context {
show figure.caption:cap=>block(sticky:true,breakable:false,cap)
if it.placement==none and measure(block(width:456.4pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let val(k)=slots.at(k,default:[])
let has(k)=val(k) not in (none,[],[ ],"") and measure(block(width:456.4pt,val(k))).height > .1pt
let title=meta.at("title",default:"")
set document(title:if title in (none,""){ "河北省教育科学规划课题设计论证活页"}else{title})
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
let parts=(("basis","选题依据"),("body","研究内容"),("methods","思路方法"),("innovation","创新之处"),("outcomes","预期成果"),("research-base","研究基础和条件保障"))
let active=refs or parts.any(p=>has(p.first()))
let fixed(h,v)=block(width:100%,above:0pt,below:0pt,height:h,v)
v(20.75pt)
fixed(31.7pt,move(dx:-9.9pt,table(columns:(63.2pt,120.7pt),rows:(31.7pt,),stroke:1.5pt,inset:0pt,[],[])))
v(47.2pt)
fixed(42.7pt,align(center,text(font:zh-sans,size:22pt,top-edge:22pt)[河北省教育科学规划课题设计论证活页]))
fixed(31.2pt,align(center,text(font:zh-kai,size:16pt,top-edge:16pt)[（不超过6000 字）]))
let expl(h,dx,v)=fixed(h,move(dx:dx,block(width:100% + 5pt,text(tracking:-.16pt,v))))
expl(31.2pt,16.55pt,[（填写说明：本表供匿名评审使用。填写时，不得出现课题申请人和课题组成员的姓名、单位、刊])
expl(31.2pt,-4.45pt,[物或出版社名称、发表时间或刊期等可能判断出申请人姓名及单位的任何信息，统一用×××代表，否])
expl(31.2pt,-4.45pt,[则，评审时一律按最低分处置。课题名称要与《申请评审书》一致，一般不加副标题。本表用A4 版面])
expl(36.95pt,-4.45pt,[排版）])
let title-row=text(size:15pt,top-edge:15pt)[#text(font:zh-sans)[课题名称：]#if title not in ("",none){title}]
let title-height=calc.max(25.2pt,measure(block(width:456pt,title-row)).height+7pt)
block(width:100%,height:title-height,above:0pt,below:0pt,sticky:true,inset:(x:5.4pt,top:3.6pt),stroke:(top:1.5pt,left:1.5pt,right:1.5pt,bottom:1.5pt),title-row)
block(width:100%,height:202.2pt,above:0pt,below:0pt,breakable:false,inset:(x:5.4pt,top:4.0pt),stroke:(left:1.5pt,right:1.5pt,bottom:.5pt),{
fixed(20pt,strong[（填写提示不可删）])
fixed(20pt,[#strong[1.选题依据：]选题的政策与实践依据；国内外相关研究的学术史梳理；本课题相对已有研究的独到])
fixed(20pt,[学术价值和应用价值。])
fixed(20pt,[#strong[2.研究内容：]本课题核心概念界定；主要目标；整体框架、重点难点。])
fixed(20pt,[#strong[3.思路方法：]本课题研究的基本思路、具体研究方法、研究计划及其可行性。])
fixed(20pt,[#strong[4.创新之处：]本课题在学术思想、学术观点、研究方法等方面的特色和创新。])
fixed(20pt,[#strong[5.预期成果：]本课题研究预期成果形式、使用去向及预期社会效益。（略写）])
fixed(20pt,[#strong[6.研究基础和条件保障：]申请人主要学术简介、前期相关研究成果及核心观点；完成本课题研究的])
fixed(20pt,[时间保证、资料设备等科研条件。])
fixed(20pt,[#strong[7.参考文献：]开展本课题研究的主要参考文献。])
})
pagebreak(weak:true)
block(width:100%,height:if active {auto}else{246.95pt},above:0pt,below:0pt,breakable:active,inset:(x:5.4pt,y:8pt),stroke:(top:.5pt,left:1.5pt,right:1.5pt,bottom:1pt),{
for (i,(k,h)) in parts.enumerate(){
if has(k){block(above:0pt,below:9.5pt,sticky:true,strong(str(i+1)+". "+h));val(k);parbreak()}
}
if refs{block(above:0pt,below:9.5pt,sticky:true,strong[7. 参考文献]);render-bib(val("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
})
}
