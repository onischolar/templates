#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=473.4pt
  let title=meta.at("title",default:"")
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let s(k)=slots.at(k,default:[])
  let present(k)=if k=="bibliography" {(slots.at("bibliography", default: none) not in (none, [], [ ]))} else {s(k) not in ([],none) and measure(block(width:W - 10.8pt,s(k))).height>0.1pt}
  let rows=(
    ("1","选题说明","选题所研究的具体问题、研究视角和核心概念（300 字以内）。","topic-statement"),
    ("2","选题依据","研究动态（略写）；相对于已有研究特别是同类项目的独到学术价值和应用价值。","rationale"),
    ("3","研究内容","课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）","body"),
    ("4","创新之处","在学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5","预期成果","成果形式、宣传转化及预期学术价值和社会效益等。（略写）","outcomes"),
    ("6","参考文献","开展本课题研究的主要中外参考文献。（略写）","bibliography"),
  )
  let filled=rows.any(k=>present(k.last())) or present("framework")
  set document(title:if title in (none,""){"贵州省教育厅思想政治教育研究课题论证活页"}else{title},author:())
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set page(paper:"a4",margin:(left:61pt,right:61pt,top:85.05pt,bottom:70.9pt),header:none,footer-descent:14pt,
    footer:context {
      let p=counter(page).get().first()
      let f=text(font:latin-serif,size:14pt,[— #p —])
      if calc.odd(p) {pad(right:110.2pt,align(right,f))}else{pad(left:4.3pt,align(left,f))}
    })
  set table(align:left+top)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:song,size:12pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let cent(c)=block(width:W,above:0pt,below:0pt,align(center,text(font:zh-serif,size:18pt,weight:"bold",c)))
  place(top+left,dx:4.3pt,dy:8pt,text(font:hei,size:16pt)[附件 3])
  place(top+left,dy:63pt,cent([省教育厅 2027 年度思想政治教育研究课题]))
  place(top+left,dy:91pt,cent([论证活页]))
  v(112.35pt)
  let line=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    text(font:hei,size:15pt,[课题名称：#if title!=none{title}])
  })
  let titleH=calc.max(45.8pt,measure(block(width:W - 10.8pt,line)).height+12pt)
  block(width:W,height:titleH,above:0pt,below:0pt,breakable:false,inset:(x:5.4pt),stroke:.5pt,align(horizon,line))
  let frame(c,h:auto)=block(width:W,height:h,above:0pt,below:0pt,breakable:h==auto,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt), inset:(top:5.5pt,bottom:6pt,left:5.4pt,right:5.4pt),c)
  if not filled {
    frame({
      set par(first-line-indent:(amount:32pt,all:true),leading:10.05pt,spacing:10.05pt,justify:false)
      strong([本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。（7000 字以内）])
      parbreak()
      for (i,label,guide,_) in rows { [#i. #strong([\[#label\]])　#guide];parbreak() }
    },h:474.8pt)
  }else{
    frame({
      for (i,label,_,k) in rows {
        if present(k) or (k=="body" and present("framework")) {
          heading([#i. \[#label\]],level:1,numbering:none,outlined:false)
          if k=="bibliography" {render-bib(s(k),size:12pt,leading:8pt)}
          else {set par(first-line-indent:(amount:24pt,all:true));s(k)}
          if k=="body" and present("framework") {
            heading([整体框架],level:2,numbering:none,outlined:false)
            set par(first-line-indent:(amount:24pt,all:true));s("framework")
          }
        }
      }
    })
  }
  v(9.4pt)
  block(width:W,above:0pt,below:0pt,inset:(left:4.3pt),breakable:false,{
    set text(font:zh-kai,size:10.5pt);set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    [说明：1.活页文字表述中不得出现任何可能透露申报人身份的信息。]
    parbreak()
    pad(left:48pt,[2.课题名称要与《申报书》一致，一般不加副标题。])
  })
}
