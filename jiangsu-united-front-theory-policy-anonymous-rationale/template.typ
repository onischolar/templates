#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:[])
 let fs=latin-serif.slice(0,2)+zh-fangsong
 let song=latin-serif.slice(0,2)+zh-serif
 let hei=latin-serif.slice(0,2)+zh-sans
 let kai=latin-serif.slice(0,2)+zh-kai
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(left:76.5pt,right:76.5pt,top:102pt,bottom:102pt),header:none,footer:none)
 set text(font:fs,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
 set par(leading:8pt,spacing:8pt,first-line-indent:(amount:28pt,all:true),justify:false)
 set align(left+top)
 v(7.6pt)
 block(width:100%,above:0pt,below:0pt,align(left,{set par(first-line-indent:0pt);text(font:hei,size:16pt,top-edge:16pt)[附件3]}))
 v(14.3pt)
 block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);text(font:song,size:22pt,weight:"bold",top-edge:22pt,tracking:-.2pt)[2026年江苏省统战理论政策研究课题]}))
 v(14pt)
 block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);text(font:song,size:22pt,weight:"bold",top-edge:22pt,tracking:-.2pt)[论证活页]}))
 v(13.8pt)
 show heading:it=>block(above:8pt,below:8pt,sticky:true,align(left,text(font:hei,size:14pt,weight:"bold",it.body)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 let section(t,c)={
   block(above:0pt,below:1cm - 14pt,sticky:c!=[],{set par(leading:1cm - 14pt,spacing:1cm - 14pt,first-line-indent:0pt);text(t)})
   if c!=[]{c;v(8pt)}
 }
 let body=[
   #context{
     let field={set align(left+top);set par(first-line-indent:0pt);text(font:hei,size:15pt,top-edge:15pt)[课题名称：#meta.title]}
     let ht=measure(field,width:436pt).height
     block(width:100%,height:calc.max(52.8pt,ht+31.8pt),stroke:(bottom:.5pt),inset:(left:1mm,right:1mm,top:19.8pt),above:0pt,below:0pt,field)
   }
   #block(width:100%,above:0pt,below:0pt,inset:(left:1mm,right:1mm,top:8.9pt,bottom:0pt),[
      #section("一、包括本课题研究的意义和价值，国内外研究现状和发展趋势，当前须解决的主要问题特别是新问题等。",s("previous-research"))
      #section("二、包括课题研究的总体框架、创新思路、研究方法、重点难点分析等。",s("body"))
      #section("三、课题研究的目标、创新点、对策措施、政策建议或实施方案等。",s("objectives"))
      #section("四、负责人和主要成员近年来与本课题研究相关的研究成果及社会反响；所在单位或团队的相关工作基础、项目组织及保障机制等。",s("research-basis"))
      #section("五、请按照课题研究时间要求，按月划分工作节点，并明确关键的、必须实现的节点目标",s("schedule"))
      #if (slots.at("bibliography", default: none) not in (none, [], [ ])){block(sticky:true,above:8pt,below:8pt,text(font:hei)[参考文献]);render-bib(s("bibliography"),size:14pt,leading:8pt,entry-spacing:8pt);if slots.at("bib_entries",default:()).len()==0{v(8pt)}}
   ])
 ]
 context {
   let h=measure(body,width:442pt).height
   if h < 324.7pt {
     block(width:100%,height:324.7pt,breakable:false,stroke:.5pt,inset:0pt,body)
   }else{
     block(width:100%,breakable:true,stroke:.5pt,inset:0pt,body)
   }
 }
 block(width:100%,above:6.8pt,below:0pt,{
   set text(font:kai,size:14pt,top-edge:14pt)
   set par(leading:11.8pt,spacing:11.8pt,first-line-indent:(amount:21pt,all:true),justify:false)
   block(above:0pt,below:11.8pt,{set par(first-line-indent:0pt);[说明：]})
   "1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。"
   parbreak()
   "2.课题名称要与《申报书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。"
   parbreak()
   "3.为便于专家评审，标题用黑体字，正文请使用word版中文（简体）方正仿宋4号字，行间距22磅，段落首行缩进2字符，不少于7000字。"
 })
}
