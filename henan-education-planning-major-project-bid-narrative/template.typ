#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  let black=latin-serif.slice(0,2)+zh-sans
  set document(title:meta.title,author:())
  let official-mark=place(top+left,dx:308.2pt,dy:454.65pt,
    move(dx:-353.52pt,dy:-25.15pt,rotate(-45deg,origin:center,reflow:false,
      block(width:707.05pt,height:50.3pt,align(center+horizon,
        scale(x:88.38%,y:100%,origin:top+left,reflow:true,
          box(width:800.1pt,text(font:zh-kai,size:50pt,fill:rgb("#d9d9d9").transparentize(50%),
            top-edge:50pt,bottom-edge:0pt)[河南省教育科学规划领导小组办公室])))))))
  set page(paper:"a4",margin:(left:61.4pt,right:61.3pt,top:72.25pt,bottom:72pt),
    background:context {official-mark;place(top+left,dx:90.1pt,dy:790pt,text(font:zh-serif,size:15pt,top-edge:15pt,bottom-edge:0pt,[— #counter(page).display("1") —]))})
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:8.5pt,spacing:8.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let title(t,size:15pt,h:22.2pt)=block(width:100%,height:h,above:0pt,below:0pt,pad(left:28.7pt,text(font:black,size:size,top-edge:size,t)))
  let labels=("表 4.研究现状和选题价值","表 5.研究框架和预期目标","表 6.研究思路和研究方法","表 7.重点难点和创新之处","表 8.参考文献和研究资料","表 9.研究进度和任务分工")
  let lines=(
    ([填写参考提示：1.选题依据。2.研究综述，对已有相关代表性成果及观点作出评价。3.本研究],[的学术价值和社会价值。]),
    ([填写参考提示：1.主要研究对象、核心概念界定和总体研究框架。2.主要研究内容。3.本课题],[研究在理论创新、实践应用、服务决策等方面的预期目标。]),
    ([填写参考提示：1.本课题的总体思路、研究视角和研究路径，具体阐明研究思路的学理依据、],[科学性和可行性。2.针对本课题研究问题拟采用的具体研究方法、研究手段和技术路线，说明其适用],[性和可操作性。]),
    ([填写参考提示：1.本课题拟解决的关键性问题和重点难点问题，分别阐述解决这些问题的理由],[和依据。2.推进相关领域知识创新、理论创新、方法创新和应用创新方面的重要作用。]),
    ([填写参考提示：按文献规范列出本项目研究所涉及的主要参考文献，简要说明重要文献资料概],[况和选择依据。]),
    ([填写参考提示：1.本课题研究的实地调研（或实验）方案、资料文献搜集整理方],[案、总体进度安排。2.主持人和课题组成员的具体任务分工和投入时间。3.主要阶段性],[成果和最终成果的名称、形式、字数，成果出版或发表、宣传推介的方式和计划。]),
  )
  let keys=("rationale","body","methods","innovation","research-materials","schedule")
  let heights=(564.8pt,608.2pt,608.2pt,608.2pt,608.2pt,578.8pt)
  let row(t,w,indent:0pt)=context {
    let tt=text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,t)
    let n=measure(box(tt)).width+1pt
    let avail=w - indent - .3pt
    block(height:19pt,above:0pt,below:0pt,pad(left:indent,scale(x:if n>avail {avail / n*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:n,tt))))
  }
  for i in range(6) {
    if i>0 {pagebreak(weak:true)}
    v(if i in (2,5) {40.2pt}else{9pt})
    if i==0 {title([三、课题设计论证],h:31.2pt)}
    if i==5 {title([四、研究计划],h:31.2pt)}
    title(labels.at(i),size:if i in (0,5) {14pt}else{15pt})
    let w=if i==5 {415.3pt}else{472.6pt}
    context {
      let c={
        block(sticky:true,above:0pt,below:0pt,{
          for (j,t) in lines.at(i).enumerate(){row(t,w - 10.9pt,indent:if j==0 {30pt}else{0pt})}
        })
        if s(keys.at(i))!=[] {block(above:6pt,below:0pt,s(keys.at(i)))}
        if i==4 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:8.5pt,render-bib(s("bibliography")))}
        if i==5 {
          for a in authors {
            let n=a.at("name",default:"")
            let org=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").dedup().join("；")
            let task=a.at("project_task",default:"")
            par([#text(weight:"bold",n)#if org not in ("",none) { [（#org）] }#if task!="" { [：#task] }])
          }
        }
      }
      let h=heights.at(i)
      let natural=measure(block(width:w - 10.9pt,c)).height+16pt
      pad(left:if i==5 {28.6pt}else{0pt},block(width:w,height:if natural>h {auto}else{h},breakable:natural>h,stroke:.5pt,
        inset:(x:5.45pt,top:5.2pt,bottom:10.8pt),above:0pt,below:0pt,c))
    }
  }
  pagebreak(weak:true)
  v(40.2pt)
  title([五、预期研究成果],h:31.2pt)
  title([表 10.预期研究成果],size:14pt)
  let cols=(44.2pt,219.7pt,70.9pt,70.9pt,56.8pt)
  let data=range(1,11).map(i=>{
    let p="output"+str(i)+"_"
    let a=val(p+"title");let b=val(p+"type");let c=val(p+"date");let d=if blind {""}else{val(p+"leader")}
    (if (a,b,c,d).any(x=>x!="") {str(i)}else{""},a,b,c,d)
  })
  context {
    let hs=data.map(r=>r.zip(cols).map(x=>measure(block(width:x.last() - 8pt,x.first())).height+10pt).fold(45.84pt,calc.max))
    pad(left:5pt,align(left,block(width:462.5pt,table(columns:cols,rows:(45.9pt,)+hs,stroke:.5pt,inset:(x:4pt,y:5pt),align:center+horizon,[序号],[成  果  名  称],[成果形式],[完成时间],[负责人],..data.flatten()))))
  }
  block(width:100%,above:4pt,below:0pt,pad(left:32pt,right:32pt,{
    set text(font:zh-fangsong,size:12pt,top-edge:12pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    block(breakable:false,above:0pt,below:0pt,{
      block(height:20pt,above:0pt,below:0pt,pad(left:30pt,[注：预期研究成果的形式和数量应科学合理，确保质量和学术水准；投]))
      block(above:0pt,below:0pt,[标时承诺的研究成果为课题评审时的重要参考和课题结题时必须达到的要件。])
    })
  }))
}
