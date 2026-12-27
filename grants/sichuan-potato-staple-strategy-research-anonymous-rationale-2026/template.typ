#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:33.7pt,right:57.68pt,top:72.75pt,bottom:79pt),header:none,background:context {
    if counter(page).get().first()==1 {place(top+left,dx:295.6pt,dy:801.65pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,[1]))}
  })
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:493pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let entries=(
    ("topic","选题说明","选题所研究的具体问题、研究视角和核心概念（300字以内）。"),
    ("rationale","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是国家社科基金同类项目的独到学术价值和应用价值。"),
    ("body","研究内容","课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）"),
    ("innovation","创新之处","在学术观点、研究方法等方面的特色和创新。"),
    ("outcomes","预期成果","成果形式、宣传转化及预期学术价值和社会效益等。（略写）"),
    ("foundation","研究基础","申请人前期相关代表性研究成果、核心观点等。（略写）"),
    ("bibliography","参考文献","开展本课题研究的主要中外参考文献。（略写）"),
  )
  let filled=refs or entries.any(e=>has(e.first()))
  let param(k)={let val=meta.at(k,default:"");if val in ("",none){[]}else{val}}
  let cell(value,w)=block(above:0pt,below:0pt,{
    let h=measure(block(width:w - 4pt,value)).height
    block(height:calc.max(28.35pt,h),value)
  })
  let tag(c)=text(size:10.5pt,c)
  let forms(c1,c2,l1,v1,l2,v2)=table(columns:(c1,c2),rows:auto,stroke:.75pt,inset:2pt,align:(center+horizon,left+top),
    table.hline(stroke:1.5pt),table.hline(y:2,stroke:1.5pt),table.vline(stroke:1.5pt),table.vline(x:2,stroke:1.5pt),
    tag(l1),cell(v1,c2),tag(l2),cell(v2,c2))
  block(width:W,above:0pt,below:0pt,pad(left:-6.9pt,right:-6.9pt,
    grid(columns:(186.6pt,1fr,189.1pt),gutter:0pt,
      forms(97.6pt,89pt,[年      度],param("year"),[编      号],[]),[],
      forms(99.8pt,89.3pt,[项 目 类 别],param("project_category"),[研 究 类 型],param("research_type")))))
  v(9.2pt)
  block(width:W,above:0pt,below:0pt,align(center,text(font:song,size:16pt,weight:"bold")[马铃薯主粮化战略研究中心项目《课题论证》活页]))
  v(7pt)
  block(width:W,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.45pt,y:8.35pt),{
    set text(font:hei,size:15pt)
    set par(leading:4pt,spacing:4pt)
    [课题名称：#title]
  })
  block(width:W,height:if filled{auto}else{481.9pt},above:0pt,below:0pt,breakable:filled,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.45pt,top:19pt,bottom:7pt),{
    block(above:0pt,below:14.25pt,sticky:true,{set text(size:10.5pt,weight:"bold");set par(leading:20.7pt,spacing:20.7pt);par(first-line-indent:(amount:21pt,all:true),[
      本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过7000字。
    ])})
    for (i,(key,label,guidance)) in entries.enumerate(){
      let present=if key=="bibliography"{refs}else{has(key)}
      block(above:0pt,below:8pt,sticky:present,par(first-line-indent:(amount:19pt,all:true),[#(i+1). #strong[#sym.bracket.l#label#sym.bracket.r] #guidance]))
      if present{
        if key=="bibliography"{render-bib(get("bibliography"),size:12pt,leading:8pt)}
        else{get(key);parbreak()}
      }
    }
  })
  v(10pt)
  block(width:W,above:0pt,below:0pt,breakable:true,{
    set text(font:zh-kai,size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    pad(left:-6.6pt,[说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。])
    parbreak()
    pad(left:18.9pt,par(first-line-indent:(amount:10.5pt,all:true),[2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]))
    parbreak()
    pad(left:29.4pt,[3.本表须用A3纸双面印制中缝装订。])
  })
}
