#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let seq=meta.at("topic_number",default:"")
  let title=meta.at("title",default:"")
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let red=rgb("#ff0000")
  set document(title:if title==none or title=="" {"贵州省哲学社会科学规划年度课题论证活页"} else {title},author:())
  set page(paper:"a4",margin:(left:45.64pt,right:45.64pt,top:56.7pt,bottom:56.7pt),header:none,
    footer-descent:17.55pt,footer:context align(center,text(size:9pt,counter(page).display("1"))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:8pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  set table(align:left+top)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading:set text(font:hei,size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let simple(t,font:song,size:12pt,color:black,weight:"regular")=text(t,font:font,size:size,fill:color,weight:weight,top-edge:size,bottom-edge:0pt)
  let pair(w,a,b,lh,width2)=grid(columns:(w,width2),align:center+horizon,
    block(width:100%,height:lh,above:0pt,below:0pt,stroke:(left:1pt,right:.75pt,top:1pt,bottom:1pt),align(center+horizon,a)),
    block(width:100%,height:lh,above:0pt,below:0pt,stroke:(right:1pt,top:1pt,bottom:1pt),inset:(x:5.4pt),align(center+horizon,b)),
  )
  let line-size=if seq==none or seq=="" {64.4pt} else {30.2pt}
  let seq-val=if seq==none or seq=="" {
    set par(leading:20.7pt,spacing:20.7pt)
    simple([与申请书封面\ 选题序号一致],size:10.5pt,color:red)
  } else {simple(str(seq),size:10.5pt)}
  align(center,grid(columns:(151.85pt,144pt,150.5pt),align:left+top,
    pair(70.85pt,simple("选题序号",size:10.5pt),seq-val,line-size,81pt),
    [],
    pair(63pt,simple("选题编号",size:10.5pt),[],line-size,87.5pt),
  ))
  v(32.2pt)
  let center-title(t)=block(width:504pt,above:0pt,below:0pt,align(center,simple(t,size:22pt,weight:"bold")))
  center-title("贵州省2026年哲学社会科学规划年度课题")
  v(6pt)
  center-title("论证活页")
  v(17.65pt)

  let labels=(
    ("1．[选题说明]","选题所研究的具体问题、研究视角和核心概念（300字以内）。","topic-statement"),
    ("2．[选题依据]","国内外相关研究的学术史梳理及研究进展（略写）；本课题相对于已有研究的独到学术价值和应用价值等。","rationale"),
    ("3．[研究内容]","本课题的研究对象、框架思路、重点难点、主要目标、研究计划及其可行性等。","body"),
    ("4．[创新之处]","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5．[预期成果]","成果形式、使用去向及预期社会效益等。（略写）","outcomes"),
    ("6．[参考文献]","开展本课题研究的主要中外参考文献。（略写）","bibliography"),
  )
  let blank={
    let row(x,y,t,font:song,color:black,size:11pt,weight:"regular")=context {
      let content=box(simple(t,font:font,size:size,color:color,weight:weight))
      let w=measure(content).width
      let avail=493.2pt - x
      place(top+left,dx:x,dy:y - 265.1pt - size,
        if w>avail {scale(x:avail/w*100%,y:100%,reflow:true,origin:top+left,content)} else {content})
    }
    block(width:493.2pt,height:513pt,above:0pt,below:0pt,breakable:false,{
      row(21.2pt,276.1pt,"本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。本表与",weight:"bold")
      row(0pt,295.1pt,"《申请书》表二内容一致，总字数不超过7000字。",weight:"bold")
      for (idx,y) in ((0,315.7pt),(1,336pt),(2,378pt),(3,420pt),(4,441.7pt),(5,462.7pt)) {
        let (h,guide,_)=labels.at(idx)
        row(19.2pt,y,h,font:hei)
        if idx==1 {
          row(98.6pt,y,"国内外相关研究的学术史梳理及研究进展（略写）；本课题相对于已有研究的独")
          row(98.6pt,357pt,"到学术价值和应用价值等。")
        } else {row(98.6pt,y,guide)}
      }
      row(86.9pt,399pt,"（框架思路要列出研究提纲或目录）")
      row(21.2pt,519.9pt,"注：本年度《活页》不填【研究基础】；研究内容中需要单列框架思路。",font:hei,color:red,size:12pt,weight:"bold")
      for (x,y,t) in (
        (21.2pt,551.1pt,"1.《活页》和《申请书》“课题设计论证”应一致，字数一律不超过7000字（含图表内"),
        (0pt,597.9pt,"容，其中《选题说明》不超过300字，须严格控制字数）。"),
        (21.2pt,640.1pt,"2.“选题说明”作为课题评审中的重要内容，必须按要求认真提炼。"),
        (24.5pt,682.3pt,"3.请用合适的字体字号（如小4或5号宋体）和行距排版，各级标题可用黑体字。不要因"),
        (0pt,713.5pt,"字体太小、行距过密而影响专家阅读评审。"),
        (21.2pt,739.2pt,"4.撰写时，上述1-6提示语句可删除，但建议依次放于行文中，保持提示原序号，规范序"),
        (0pt,759.2pt,"号层次，一般为：一、（一）1.（1），便于专家审读。同时，提示语中指出的内容，建议一"),
        (0pt,779.2pt,"一回应，不要缺项。"),
      ) {row(x,y,t,font:zh-fangsong,color:red,size:12pt)}
    })
  }
  let prose(c)={
    set par(leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true),justify:false)
    c
  }
  let section(t)={
    show heading:set block(above:8pt,below:8pt,sticky:true)
    heading(t,level:1,numbering:none,outlined:false)
  }
  context {
    let present(k)=measure(block(width:493.2pt,s(k))).height>0.1pt
    let filled=labels.any(row=>present(row.last())) or present("framework")
    let data=if not filled {blank} else {
      for (h,_,k) in labels {
        section(h)
        if k=="bibliography" {render-bib(s(k),size:12pt,leading:8pt)}
        else {prose(s(k))}
        if k=="body" and present("framework") {
          heading([框架思路],level:2,numbering:none,outlined:false)
          prose(s("framework"))
        }
      }
    }
    let formatted=[#simple("课题名称：",font:hei,size:15pt)
      #if title==none or title=="" {simple("与申请书封面选题名称一致",size:15pt,color:red)} else {simple(title,size:15pt)}]
    let ht=calc.max(41pt,measure(block(width:493.2pt,formatted)).height+8pt)
    block(width:504pt,above:0pt,below:0pt,stroke:.5pt,breakable:true,align(left+top,{
      block(width:100%,height:ht,above:0pt,below:0pt,inset:(x:5.4pt),sticky:true,breakable:false,stroke:(bottom:.5pt),
        align(left+horizon,formatted))
      block(width:100%,above:0pt,below:0pt,breakable:true,inset:(left:5.4pt,right:5.4pt,top:3.1pt,bottom:4pt),align(left+top,data))
    }))
    if not filled {
      pagebreak(weak:true)
      v(74pt)
    } else {v(10.5pt)}
  block(above:0pt,below:0pt,breakable:false,{
    set text(size:11pt,top-edge:11pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    [#simple("说明：",font:hei,size:11pt)1.《活页》文字表述中不得出现任何可能透露申请人身份的信息。]
    parbreak()
    if not filled {v(14.2pt)}
    pad(left:25.4pt,[2.课题名称要与《申请书》一致，不加副标题。])
  })
  }
}
