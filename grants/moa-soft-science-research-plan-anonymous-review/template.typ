#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(left:84.5pt,right:84.7pt,top:92.2pt,bottom:72pt),
    background:context place(top+left,dy:790pt,block(width:595.28pt,align(center,text(font:zh-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,[— #counter(page).display("1") —])))))
  set text(font:zh-fangsong,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(leading:11.75pt,spacing:11.75pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:14pt,weight:"regular")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let kw(t)=text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",stroke:.12pt,t)
  let fkw(t)=text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt,t)
  let tophead=block(width:100%,height:31.2pt,above:0pt,below:0pt,inset:(top:8pt),align(center,text(font:zh-fangsong,size:14pt,weight:"bold",stroke:.12pt)[第二部分：课题评审材料]))
  tophead
  let prompts=(
    ([#kw([一、相关研究文献简要评述])（对已有相关研究观点和方法的评价和讨], [论，1000 字以内，超出字数限制将不予评审）：]),
    ([#kw([二、研究内容和方案])（具体的研究内容；具体的调研方式、步骤及完成], [时间，2000 字以内，超出字数限制将不予评审）：]),
    ([#kw([三、研究材料和数据])（包括使用的材料与数据类型、来源及与研究课], [题的相关性等，500 字以内，超出字数限制将不予评审）：]),
    ([#kw([四、研究方法])（包括具体方法、研究程序、逻辑框架等；如果课题研究], [需要，可运用相关经济学模型等方法，500 字以内，超出字数限制将不], [予评审）：]),
    ([#kw([五、预期课题成果及完成时间])（包括课题研究预期成果、政策理论含], [义和应用前景，500 字以内，超出字数限制将不予评审）：]),
  )
  let keys=("literature-review","body","materials","methods","outcomes")
  let row(t)=context {
    let tt=text(font:zh-fangsong,size:14pt,top-edge:14pt,bottom-edge:0pt,t)
    let w=measure(box(tt)).width + 1pt
    let maxw=415pt
    block(height:25.75pt,above:0pt,below:0pt,scale(x:if w>maxw {maxw / w*100%} else {100%},y:100%,origin:top+left,reflow:true,box(width:w,tt)))
  }
  let content(i)={
    block(sticky:true,above:0pt,below:0pt,{
      for t in prompts.at(i) {row(t)}
    })
    let c=s(keys.at(i))
    if c!=[] {block(above:6pt,below:0pt,c)}
    if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:10pt,render-bib(s("bibliography")))}
  }
  context {
    let title-height=calc.max(26.2pt,measure(block(width:315.6pt,{
      set par(leading:6.3pt,spacing:6.3pt)
      fkw(meta.at("title",default:""))
    })).height + 9pt)
  table(columns:(99.9pt,162.7pt,73.5pt,90pt),rows:(42.8pt,title-height),
    stroke:.55pt,inset:(x:5pt,y:1.5pt),align:center+horizon,
    fkw([课题序号]),fkw(meta.at("topic_number",default:"")),
    [#fkw([编号])#linebreak()#text(font:zh-kai,size:9pt,top-edge:9pt)[（评审方填写）]],[],
    fkw([课题名称]),table.cell(colspan:3,align:left+horizon,fkw(meta.at("title",default:""))))
  for i in range(5) {
    if i>0 {pagebreak(weak:true)}
    context {
      let h=if i==0 {calc.max(100pt,561.1pt - (title-height - 26.2pt))}else{646.7pt}
      let v=content(i)
      let natural=measure(block(width:415pt,v)).height + 13pt
      block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,stroke:.55pt,
        inset:(x:5.4pt,top:5.4pt,bottom:7.6pt),above:0pt,below:0pt,v)
    }
  }
  }
}
