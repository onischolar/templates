#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493.2pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title)
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:72pt,bottom:70pt),header:none,footer:context {align(center,move(dx:-13pt,dy:0pt,text(font:latin-serif,size:13pt,top-edge:13pt,str(counter(page).get().first()))))})
  set text(font:song,size:14pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:493.2pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let items=(
    ("topic-statement","选题说明","选题所研究的具体问题、研究视角、核心概念、总体观点。"),
    ("rationale","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。"),
    ("body","研究内容","本课题的主要目标、重点难点、整体框架、研究计划及可行性分析等（框架思路要列出提纲或目录）。"),
    ("innovation","创新之处","在学术探索、方法改进等方面的特色和创新。"),
    ("outcomes","预期成果","成果形式、转化路径及预期学术价值和社会效益等（略写）。"),
    ("bibliography","参考文献","开展本课题研究的主要中外参考文献（略写）。"),
  )
  let filled=items.any(e=>has(e.first())) or refs
  let record=meta.at("topic_name",default:"")
  let topic=if record in (none,""){[]}else{record}
  let labels(body)={
    set text(font:hei,size:15pt,top-edge:15pt)
    set par(leading:9pt,spacing:9pt)
    body
  }
  block(width:W,above:0pt,below:0pt,align(center,move(dy:5.2pt,[
    #set text(size:22pt,top-edge:22pt,weight:"bold",tracking:-.55pt)
    #set par(leading:8pt,spacing:8pt)
    2026年湖北省社会科学基金#linebreak()
    习近平党建思想专项课题论证活页
  ])))
  v(46.85pt)
  let topic-cell=labels([选题名称：#topic])
  let title-cell=labels([课题名称：#title])
  let row1=calc.max(34.4pt,measure(block(width:325.2pt,topic-cell)).height+6pt)
  let row2=calc.max(34.5pt,measure(block(width:493.2pt,title-cell)).height+6pt)
  block(width:W,above:0pt,below:0pt,table(
    columns:(336pt,168pt),rows:(row1,row2),stroke:.5pt,
    inset:(x:5.4pt,y:3pt),align:left+horizon,
    topic-cell,labels([评审编号：]),
    table.cell(colspan:2,title-cell),
  ))
  block(width:W,height:if filled{auto}else{469.5pt},breakable:filled,above:0pt,below:0pt,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:none),
    inset:(x:5.4pt,top:10.05pt,bottom:6pt),{
      set par(first-line-indent:(amount:21pt,all:true),leading:6pt,spacing:6pt,justify:false)
      strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过8000字。]
      parbreak()
      for (i,(key,label,prompt)) in items.enumerate(){
        let hdr=[#(i+1).\[#label\]]
        if not filled {[#hdr #h(7pt)#prompt];parbreak()}
        else if (key=="bibliography" and refs) or has(key){
          block(sticky:true,above:6pt,below:6pt,[#h(21pt)#hdr])
          if key=="bibliography"{render-bib(get("bibliography"),size:14pt,leading:6pt)}
          else{get(key);parbreak()}
        }
      }
    })
  v(14.55pt)
  block(width:W,above:0pt,below:0pt,breakable:false,inset:(left:44.4pt,right:0pt),{
    set text(font:kai,size:14pt,top-edge:14pt)
    set par(leading:6pt,spacing:6pt,justify:false)
    [说明：1. 请勿填写“评审编号”栏。]
    parbreak()
    pad(left:38.5pt,[
      2. 活页文字表述中不得出现任何可能透露申请人身份的信息。
      #parbreak()
      3. 课题名称要与《申请书》一致，一般不加副标题。
    ])
  })
}
