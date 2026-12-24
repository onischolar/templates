#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=442.8pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let title=meta.at("title",default:"")
  let get(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{get(k) not in ([],none) and measure(block(width:W - 11pt,get(k))).height>.1pt}
  let keys=("body","conditions","schedule","bibliography")
  let filled=keys.any(has)
  set document(title:if title in (none,""){"常德市人大制度理论研究专项课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(x:76.3pt,top:72.3pt,bottom:72.3pt),header:none,footer:none)
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:12pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dx:13.8pt,dy:5.6pt,text(font:hei,size:16pt)[附件3])
  place(top+left,dy:74.6pt,block(width:W,above:0pt,below:0pt,align(center,
    text(font:song,size:18pt,weight:"bold")[2026 年度人大制度理论研究专项课题论证活页])))
  v(109.2pt)
  let name={set text(font:hei,size:15pt);set par(leading:5pt,spacing:5pt);[课题名称：#if title!=none{title}]}
  let name-h=calc.max(37.5pt,measure(block(width:W - 11pt,name)).height+10pt)
  block(width:W,height:name-h,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.5pt),align(left+horizon,name))
  let frame(c,h:auto,top:true,padtop:2pt)=block(width:W,height:h,above:0pt,below:0pt,breakable:h==auto,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if top{.5pt}else{none}),inset:(x:5.5pt,top:padtop,bottom:5.5pt),c)
  let lead={
    set text(size:10.5pt,weight:"bold")
    set par(leading:20.7pt,spacing:20.7pt)
    [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。]
    parbreak()
    h(2.6pt)
    [（重点说明：活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。）]
  }
  let reason=[研究本课题的意义、解决的主要问题及研究基本思路（1000字以内）：]
  let conditions=[完成本课题的条件分析（包括前期研究基础、参加人员状况、研究方法）（1000字以内）：]
  let schedule=[研究计划、成果形式（包括研究计划及其可行性、预期成果形式及社会效益）：]
  let refs=[参考文献：]
  let field(t,key)={
    block(width:100%,above:0pt,below:8pt,sticky:has(key),t)
    if has(key){
      if key=="bibliography"{render-bib(get(key),size:12pt,leading:8pt)}else{get(key)}
    }
  }
  frame({lead;parbreak();v(2.4pt);field(reason,"body")},h:if filled{auto}else{263.7pt},top:false,padtop:8.3pt)
  if not filled{pagebreak()}
  frame(field(conditions,"conditions"),h:if filled{auto}else{291.5pt},top:not filled)
  frame(field(schedule,"schedule"),h:if filled{auto}else{293.3pt},top:false)
  if not filled{pagebreak()}
  frame(field(refs,"bibliography"),h:if filled{auto}else{265.1pt},top:not filled)
  v(8.3pt)
  pad(left:13.8pt,right:13.8pt,block(above:0pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    [说明：];parbreak()
    [1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。];parbreak()
    [2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。];parbreak()
    [3.本表须用A3纸双面印制中缝装订，一般为8个A4版面，正文请用合适字号行距排版，各级标题可用黑体字。]
  }))
}
