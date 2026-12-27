#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let f(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let exists(v)=v!=[] and v!=none and repr(v.func()) not in ("space","parbreak","linebreak")
  let white(v)=if v==""{[ ]}else{v}
  let project-kind=(key:"重点课题",general:"一般课题",youth:"青年课题").at(f("project_category"),default:"")
  let labels=([选题依据],[研究内容],[思路方法],[创新之处],[预期成果],[研究基础],[后续研究计划],[参考文献])
  let hints=(
    [选题的现实背景或问题；国内外相关研究的梳理及研究动态；本课题相对于已有研究的学术价值和现实意义等],
    [本课题的研究对象、研究框架与主要内容、拟达到的目标等],
    [本课题研究的基本思路、具体研究方法、研究步骤和时间等],
    [在学术观点、研究方法、实践改进等方面的特色和创新],
    [成果形式含论文、著作、研究报告等，使用去向及预期社会效益等],
    [前期相关实践、研究成果等],
    [可不填],
    [开展本课题研究的主要中外参考文献])
  let ids=("body","research-content","research-methods","innovation","expected-outcomes","research-basis","follow-up-plan","bibliography")
  let caps=ids.map(k=>s(k))
  let empty=not caps.any(exists)
  let folio=context {
    let n=counter(page).get().first()
    align(if calc.odd(n){left}else{right},pad(x:18pt,text(font:zh-serif,size:12pt)[— #n —]))
  }
  set document(title:f("title"),author:())
  set page(paper:"a4",margin:(left:66.5pt,right:75.8pt,top:107.5pt,bottom:99pt),
    footer-descent:9%,footer:folio)
  set text(font:zh-kai,lang:"zh",size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:11pt)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none{block(above:step,below:step,it)}
    else{set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  let center-line(content,n,family,spacing:0pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,
    align(center,text(content,font:family,size:n,top-edge:n,tracking:spacing,weight:weight)))
  v(11pt)
  center-line([江西省教育科学规划课题],22pt,zh-serif,spacing:5pt,weight:"bold")
  v(19pt)
  center-line([（常规课题）],15pt,zh-kai,spacing:4pt)
  v(9pt)
  center-line([申　报　书（活页）],22pt,zh-sans)
  v(7pt)
  pad(x:5.5pt,[(说明：以下内容为《活页》，供专家匿名评审使用，并务请转换成 PDF 电子版。字数控制在 5000 字以内。《活页》中不得出现课题主持人和课题组成员的姓名、单位名称等信息，统一用×××代替，申报类别只保留选择内容。否则，一律不予进入评审程序。)])
  block(above:0pt,below:0pt,width:100%,
    table(columns:(61pt,92pt,78pt,1fr),rows:(37pt,),stroke:.5pt,inset:5pt,align:center+horizon,
      text(font:zh-sans,size:12pt)[编 号],white(f("review_code")),text(font:zh-sans,size:12pt)[申报类别],white(project-kind)))
  block(above:14pt,below:20pt,width:100%,inset:(x:6pt),grid(columns:(79pt,1fr),align:left+top,
    text(font:zh-sans,size:13pt)[课题名称：],
    block(width:100%,stroke:(bottom:1.4pt),inset:(bottom:4pt),text(font:zh-serif,size:12pt,white(f("title"))))))
  let framed(i,space:none)={
    let title=[#text(weight:"bold")[#(i+1).#labels.at(i)]（#hints.at(i)）]
    block(width:100%,above:0pt,below:0pt,sticky:true,stroke:.5pt,inset:(x:5pt,y:4pt),title)
    let raw=caps.at(i)
    let value=if i==7 and exists(raw){render-bib(raw)}else if exists(raw){raw}else{[]}
    block(width:100%,above:0pt,below:0pt,breakable:space==none,stroke:(left:.5pt,right:.5pt,bottom:.5pt),
      inset:(x:5pt,y:5pt),if space==none{if exists(raw){value}else{v(34pt)}}else{block(height:space,[])})
  }
  if empty{
    framed(0,space:337pt)
    pagebreak(weak:true)
    framed(1,space:290pt); framed(2,space:284pt)
    pagebreak(weak:true)
    framed(3,space:301pt); framed(4,space:266pt)
    pagebreak(weak:true)
    framed(5,space:222pt); framed(6,space:67pt); framed(7,space:249pt)
  }else{
    for i in range(8){framed(i)}
  }
}
