#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let title=val("title")
  let works=range(1,21).map(i=>(val("work"+str(i)+"_title"),val("work"+str(i)+"_type"))).filter(x=>x.first()!="")
  set document(title:title,author:())
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:45.7pt,right:45.7pt))
  set text(font:zh-serif,size:16pt,top-edge:16pt,bottom-edge:0pt,lang:"zh",overhang:false)
  set par(leading:14pt,spacing:14pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:16pt)
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let titlefont=latin-serif.slice(0,2)+zh-sans
  v(7.5pt)
  block(above:0pt,below:0pt,pad(left:44.4pt,text(font:titlefont,size:16pt,top-edge:16pt)[附件 2]))
  v(32.2pt)
  pad(left:18.9pt,align(left,block(width:149.7pt,table(columns:(68.7pt,81pt),rows:(31.2pt,),stroke:0.75pt,inset:(x:5.4pt,y:2pt),align:left+horizon,
    text(font:zh-serif,size:10.5pt)[项目编号],text(font:zh-serif,size:10.5pt,val("project_number"))))))
  v(17.5pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:titlefont,size:22pt,weight:"bold",top-edge:22pt)[退役军人事务部课题论证活页]))
  v(95.05pt)
  let title-row=block(width:100%,above:0pt,below:0pt,inset:(x:5.4pt,top:9pt,bottom:7.7pt),stroke:.5pt,[
    #text(font:titlefont,size:15pt,top-edge:15pt)[课题名称：]#text(font:zh-serif,size:15pt,title)
  ])
  title-row
  let prompt=block(above:0pt,below:0pt,sticky:true,{
    set par(first-line-indent:0pt,leading:14pt,spacing:14pt)
    block(height:30pt,above:0pt,below:0pt,pad(left:21pt,[#strong[本表与《申请书》有关内容一致，]主要从课题研究意义、主要内]))
    block(height:30pt,above:0pt,below:0pt,[容、基本思路和方法、重点难点和创新之处等方面进行论述。#strong[总字数]])
    block(above:0pt,below:0pt,[#strong[不超过 3000 字。]])
  })
  let note=block(width:100%,above:0pt,below:0pt,pad(left:18.9pt,right:18.9pt,{
    set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
    set par(leading:5.1pt,spacing:5.1pt)
    [说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参与评审资格。]
    v(15.6pt)
    pad(left:36pt,[2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果])
    v(15.6pt)
    pad(left:25.5pt,[形式（如论文、专著、研究报告等），#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时]])
    v(15.6pt)
    pad(left:25.5pt,[#strong[间或刊期]等，填报的相关研究成果不超过 20 项。])
  }))
  context {
    let filled=measure(block(width:490pt,s("body"))).height>.1pt or works.len()>0 or (slots.at("bibliography", default: none) not in (none, [], [ ]))
    if not filled {
      block(width:100%,height:430.5pt,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.4pt,top:6.6pt,bottom:6pt),prompt)
      pagebreak(weak:true)
      block(width:100%,height:551.9pt,above:0pt,below:0pt,stroke:.5pt,[])
      v(9pt)
      note
    } else {
      block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.5pt,inset:(x:5.4pt,top:6.6pt,bottom:8pt),{
        prompt
        v(14pt)
        s("body")
        if works.len()>0 {
          block(sticky:true,above:14pt,below:14pt,text(weight:"bold")[前期相关研究成果])
          for (i,w) in works.enumerate(){
            [#(i+1). #w.first()#if w.last()!="" { [（#w.last()）] }]
            parbreak()
          }
        }
        if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
          block(above:14pt,render-bib(s("bibliography")))
        }
      })
      v(9pt)
      note
    }
  }
}
