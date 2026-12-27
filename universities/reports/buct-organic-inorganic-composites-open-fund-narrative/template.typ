#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:89.95pt,right:89.95pt,top:72pt,bottom:72pt))
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",overhang:false)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let names=("项目的立项依据和意义","研究目标与研究内容、拟解决的关键科学问题","拟采取的研究方案和技术路线","研究基础与工作条件","申请人学术简历","年度研究计划及预期研究结果")
  let keys=("rationale","body","methods","foundation","applicant-cv","schedule")
  let nums=("一","二","三","四","五","六")
  v(8.9pt)
  block(height:59.15pt,width:100%,above:0pt,below:0pt,text(font:latin-serif.slice(0,2)+zh-sans,size:15pt,top-edge:15pt)[四、报告正文])
  for i in range(6) {
    let box-content={
      block(width:100%,sticky:true,above:0pt,below:10pt,{
        set text(font:zh-serif,size:14pt,weight:"regular",top-edge:14pt,bottom-edge:0pt)
        grid(columns:(42pt,1fr),align:top,[(#nums.at(i))],names.at(i))
      })
      if i!=4 or not blind {s(keys.at(i))}
      if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:8pt,render-bib(s("bibliography")))}
    }
    let h=if i==0 {76.3pt}else{95.65pt}
    context {
      let natural=measure(block(width:415.38pt,box-content)).height+8pt
      block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,above:0pt,below:0pt,box-content)
    }
  }
}
