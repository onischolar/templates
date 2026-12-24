#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:[])
 let fs=latin-serif.slice(0,2)+zh-fangsong
 let serif=latin-serif.slice(0,2)+zh-serif
 let hei=latin-serif.slice(0,2)+zh-sans
 set document(title:meta.title,author:())
 set page(width:612pt,height:859pt,margin:(left:92pt,right:86pt,top:114pt,bottom:100pt),header:none,footer:none)
 set text(font:fs,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:false)
 set align(left+top)
 grid(columns:(72pt,72pt),stroke:.6pt,inset:(x:1pt,y:3pt),align:center+horizon,rows:(22pt,),text(size:14pt)[课题类别],text(size:14pt,meta.at("project_category",default:"")))
 v(43pt)
 block(width:100%,above:0pt,below:8pt,align(center,text(font:serif,weight:"bold",size:20pt)[山西省社科联专项课题论证活页]))
 let prompt(t,c)={
   block(sticky:c!=[],above:0pt,below:8pt,inset:(left:24pt),{set par(first-line-indent:0pt);text(t)})
   c
 }
 show heading:it=>block(above:8pt,below:8pt,sticky:true,inset:(left:24pt),text(font:hei,size:12pt,weight:"bold",it.body))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 let body=[
   #block(width:100%,above:0pt,below:0pt,stroke:(bottom:.6pt),inset:(left:3pt,right:3pt,top:3pt,bottom:9pt),{set align(left+top);set par(first-line-indent:24pt);[课题名称：#meta.title]})
   #block(above:0pt,below:0pt,inset:(x:3pt,top:7pt,bottom:4pt),[
     #text(font:hei,weight:"bold")[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。本表与《申报书》表二内容一致，总字数不超过3000字。]
     #v(8pt)
     #prompt("1. 本课题国内外研究现状述评，选题意义和价值。（略写）",s("previous-research"))
     #prompt("2. 本课题研究的主要内容和重点难点，主要观点和创新之处，基本思路和方法。",s("body"))
     #prompt("3. 课题负责人近年来的前期相关研究成果，主要参考文献（两类限填20项）。",s("research-basis"))
     #if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}
     #prompt("4. 预期成果形式、使用去向及预期社会效益等。（略写）",s("outcomes"))
   ])
 ]
 context {
   let h=measure(body,width:434pt).height
   if h < 469pt {
     block(width:100%,height:469pt,breakable:false,stroke:.85pt,inset:0pt,body)
   } else {
     block(width:100%,breakable:true,stroke:.85pt,inset:0pt,body)
   }
 }
 block(above:2pt,below:0pt,{
   set text(size:10.5pt)
   set par(leading:4.5pt,spacing:4.5pt,first-line-indent:(amount:20pt,all:true),justify:false)
   [说明：]
   parbreak()
   "1. 活页文字表述中不得直接或间接透露个人信息或相关背景材料，否则取消参评资格。"
   parbreak()
   "2. 课题名称要与《申报书》一致。课题负责人的前期相关成果，只填成果名称、成果形式和发表时间，不得填写作者姓名、单位、发表刊物。课题负责人的相关著作不列入参考文献。"
   parbreak()
   "3. 页数不够可另加页。"
 })
}
