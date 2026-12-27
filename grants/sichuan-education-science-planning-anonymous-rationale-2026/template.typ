#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:441.8pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=452.8pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:74.1pt,right:68.4pt,top:85.05pt,bottom:99.2pt),header:none)
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,font:hei,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:441.8pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let entries=(
    ("rationale","1.[选题依据]","本课题的研究背景（政策依据、拟解决的理论或实践问题等）；相关研究综述（针对有关问题的研究现状、特点与趋势）；研究价值等。"),
    ("body","2. [研究设计]","本课题的核心概念界定、研究拟达成的理论或实践目标；研究的主要内容、研究思路和方法、研究计划和措施等。"),
    ("innovation","3．[价值、意义与创新之处]","选题的理论与实践价值和意义，研究在思想和观点、实践层面可能的特色和创新。"),
    ("outcomes","4．[预期成果]","成果形式、使用去向及预期社会效益等。"),
    ("foundation","5．[研究基础]","包括课题申报人在内的课题组核心成员的学术或学科背景、研究经历、研究能力、研究成果；课题前期相关研究工作、代表性研究成果。"),
    ("bibliography","6．[参考文献]","开展本课题研究的主要参考文献（限填10个）。"),
  )
  let filled=refs or entries.any(e=>has(e.first()))
  place(top+left,dx:5.4pt,dy:6.85pt,text(font:hei,size:16pt,top-edge:16pt)[附件4])
  place(top+left,dx:0pt,dy:34.55pt,block(width:W,align(center,text(font:song,size:22pt,weight:"bold",top-edge:22pt)[四川省教育科学规划课题论证活页])))
  v(92.8pt)
  block(width:W,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.5pt,top:13.1pt,bottom:12pt),{
    set text(font:fang)
    [课题名称：#title]
  })
  block(width:W,height:if filled{auto}else{420.4pt},breakable:filled,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:4.7pt,bottom:6pt),above:0pt,below:0pt,{
    block(above:0pt,below:8pt,sticky:true,{
      set text(font:fang)
      set par(leading:8pt,spacing:8pt)
      [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰，总字数不超过8000字。除“研究基础”外，本表与《申请书》内容一致。]
    })
    for (key,label,guidance) in entries{
      let present=if key=="bibliography"{refs}else{has(key)}
      block(above:0pt,below:8pt,sticky:present,{
         set text(font:fang)
         set par(leading:8pt,spacing:8pt,first-line-indent:(amount:32pt,all:true))
         [#label  #guidance]
      })
      if present {
        if key=="bibliography"{render-bib(get("bibliography"),size:12pt,leading:6pt)}
        else{set par(first-line-indent:(amount:24pt,all:true));get(key);parbreak()}
      }
    }
  })
  v(5.85pt)
  block(width:W,above:0pt,below:0pt,inset:(x:5.4pt),breakable:true,{
    set text(font:fang)
    set par(leading:10.05pt,spacing:10.05pt)
    [说明：]
    parbreak()
    [1.活页文字表述中不得直接或间接透露个人及单位信息或相关背景资料，否则取消参评资格。]
    parbreak()
    [2.课题名称要与《申请书》一致。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、刊物或出版社名称、发表时间或刊期、作者排序、是否核心期刊等，不得填写作者姓名和单位。]
    parbreak()
    [3.正文采用小四号宋体，1.5倍行距，各级标题采用黑体字。]
  })
}
