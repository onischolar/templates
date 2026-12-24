#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let kai=latin-serif.slice(0,2)+zh-kai
  let get(k)=slots.at(k,default:[])
  let title=meta.at("title",default:"")
  set document(title:if title in ("",none){"湖南省委社会工作部研究课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:71pt,right:56.7pt,top:57pt,bottom:59.4pt),header:none,
    background:context {
      let number=counter(page).get().first()
      place(top+left,dx:if calc.odd(number){394.6pt}else{71pt},dy:785pt,
        text(font:song,size:14pt,top-edge:14pt,bottom-edge:0pt,[— #number —]))
    })
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:song,weight:"bold",size:12pt)
  show heading:set block(sticky:true,above:4.4pt,below:4.4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:461pt,it)).height <= 190pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let B(body,height:auto,above:0pt,below:0pt,sticky:false)=block(width:100%,height:height,above:above,below:below,sticky:sticky,body)
  let sections=(
    ("rationale","研究状况和选题价值",[填写参考提示：1.国内外相关研究的学术史梳理或综述。2.对已有相关代表性成果及观点做出科学、客观、切实的分析评价，说明可进一步探讨、发展或突破的空间，具体阐明本选题相对于已有研究的独到学术价值、应用价值和社会意义（本项重点填写）。],558.8pt),
    ("body","总体框架和预期目标",[填写参考提示：1.本课题内含的总体问题、研究对象和主要内容，总体研究框架构成。2.本课题研究在学术思想理论、学科建设发展、资料文献发现利用或实践运用、服务决策等方面的预期目标。],652.7pt),
    ("methods","研究思路和研究方法",[填写参考提示：1.本课题的总体思路、研究视角和研究路径，具体阐明研究思路的学理依据、科学性和可行性。2.针对本课题研究问题拟采用的具体研究方法、研究手段和技术路线，说明其适用性和可操作性（本项重点填写）。],689.3pt),
    ("innovation","重点难点和创新之处",[填写参考提示：1.本课题拟解决的关键性问题和重点难点问题，分别阐述提炼这些问题的理由和依据。2.本课题研究在问题选择、学术观点、研究方法、分析工具、文献资料、话语体系等方面的突破、创新或推进之处（本项重点填写）。],690.1pt),
    ("sources","参考文献和研究资料",[填写参考提示：1.按引用文献规范列出本课题研究所涉及的主要中外参考文献。2.基本文献资料的总体分析和代表性文献资料的概要介绍，简要说明重要文献资料的选择依据、获取途径和利用方式。],706.6pt),
  )
  B(pad(top:10.2pt,text(font:fang,size:16pt)[附件3：]),height:51.8pt)
  B(align(center,text(size:22pt,weight:"bold")[中共湖南省委社会工作部]),height:32.5pt)
  B(align(center,text(size:22pt,weight:"bold")[2026年度研究课题论证活页]),height:44pt)
  for (i,(k,label,hint,H)) in sections.enumerate(){
    if i>0 {pagebreak(weak:true)}
    B(text(size:12pt,weight:"bold",str(i+1)+"."+label),height:17.4pt,sticky:true)
    let shift=if i < 3 {2.5pt}else{2.2pt}
    let width=if i < 3{472.6pt}else{472pt}
    let user=get(k)
    let refs=if k=="sources" and (slots.at("bibliography", default: none) not in (none, [], [ ])){render-bib(get("bibliography"),size:12pt,leading:4.4pt)}else{[]}
    let has=user not in ([],none) and measure(block(width:width - 10.8pt,user)).height > .1pt
    let rsize=measure(block(width:width - 10.8pt,refs)).height
    let inner={
      B(hint,below:if has or rsize > .1pt{4.4pt}else{0pt})
      if has{align(left,user)}
      if rsize > .1pt{refs}
    }
    let computed=measure(block(width:width - 10.8pt,inner)).height+7.8pt
    pad(left:-shift,block(width:width,height:if computed <= H{H}else{auto},breakable:computed>H,above:0pt,below:0pt,stroke:.5pt,
      inset:(top:2.1pt,bottom:5.7pt,x:5.4pt),align(left+top,inner)))
  }
  pagebreak(weak:true)
  v(32.5pt)
  B(pad(right:7.4pt,align(center,text(size:22pt,weight:"bold")[填写说明])),below:32pt,sticky:true)
  pad(right:4.7pt,{
    set text(font:kai,size:16pt)
    set par(leading:5.8pt,spacing:6.1pt,first-line-indent:(amount:21pt,all:true))
    [1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak()
    [2.本表用A3纸双面印制，中缝装订。]
  })
}
