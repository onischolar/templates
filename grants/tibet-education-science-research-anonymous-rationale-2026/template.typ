#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:432pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){""}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title,author:())
  let W=443pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set page(paper:"a4",margin:(left:79.4pt,right:72.88pt,top:57.9pt,bottom:59pt),header:none,background:context {
    place(top+left,dx:295.6pt,dy:801.65pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))
  })
  set text(font:song,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:432pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let info=(("rationale","选题依据","国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值和应用价值等。"),
    ("body","研究内容","本课题的研究对象、总体框架、重点难点、主要目标等。"),
    ("methods","思路方法","本课题研究的基本思路、具体研究方法、研究计划及其可行性等。"),
    ("innovation","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。"),
    ("outcomes","预期成果","成果形式、使用去向及预期社会效益等。"),
    ("foundation","研究基础","课题负责人前期相关研究成果、核心观点等。"),
    ("bibliography","参考文献","开展本课题研究的主要中外参考文献。"))
  let filled=info.any(e=>has(e.first())) or refs
  place(top+left,dx:291.5pt,dy:.75pt,block(width:137.9pt,table(columns:(47.2pt,90.7pt),rows:(31.2pt,),stroke:.5pt,inset:1pt,align:center+horizon,
    text(font:song,size:10.5pt,weight:"bold")[登记号],[])))
  place(top+left,dx:-8.4pt,dy:22.85pt,text(font:hei,size:16pt,top-edge:16pt)[附件3])
  place(top+left,dx:-79.4pt,dy:68.75pt,block(width:595.28pt,align(center,text(font:song,weight:"bold",size:18pt,top-edge:18pt)[西藏自治区教育科学研究2026年度课题·论证活页])))
  v(103.45pt)
  block(width:W,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.45pt,y:7.6pt),{
    set text(font:hei,size:15pt,top-edge:15pt)
    set par(leading:4pt,spacing:4pt)
    [课题名称：#title]
  })
  let story={
    block(sticky:true,above:0pt,below:13.9pt,par(first-line-indent:(amount:21pt,all:true),text(weight:"bold")[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申请书》表四内容一致，总字数不超过7000字。]))
    for (i,(k,label,help)) in info.enumerate() {
      let present=if k=="bibliography"{refs}else{has(k)}
      block(above:0pt,below:9.5pt,sticky:present,par(first-line-indent:(amount:16.7pt,all:true),[#(i+1).#strong[#sym.bracket.l#label#sym.bracket.r] #help]))
      if present {
        if k=="bibliography"{render-bib(get("bibliography"),size:10.5pt,leading:9.5pt)}
        else{get(k);parbreak()}
      }
    }
  }
  let short=measure(story,width:432.1pt).height <= 502.2pt
  block(width:W,height:if short{513.4pt}else{auto},above:0pt,below:0pt,breakable:not short,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.45pt,top:5.2pt,bottom:6pt),story)
  v(8pt)
  block(width:W,breakable:false,above:0pt,below:0pt,{
    set text(font:zh-kai,size:9pt,top-edge:9pt)
    set par(leading:3pt,spacing:3pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak()
    [2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。]
    parbreak()
    [3.本表须用A3纸双面印制中缝装订，一般为8个A4版面，《评审意见表》作为第一页。正文请用合适字号行距排版，各级标题可用黑体字。可加页。]
  })
}
