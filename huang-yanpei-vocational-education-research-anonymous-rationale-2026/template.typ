#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"a4",margin:(left:71.3pt,right:71.2pt,top:72.75pt,bottom:72pt),header:none)
  set text(font:zh-serif,size:12pt,lang:"zh",fill:black,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:442pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let val(k)=slots.at(k,default:[])
  let has(k)=val(k) not in (none,[],[ ],"") and measure(block(width:442pt,val(k))).height > .1pt
  let title=meta.at("title",default:"")
  let guide=meta.at("guide_item",default:"")
  let field(v)=if v in (none,""){[]}else{v}
  set document(title:if title in (none,""){"黄炎培职业教育思想研究规划课题活页"}else{title})
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let parts=(("basis","选题依据"),("body","研究内容"),("methods","思路方法"),("innovation","创新之处"),("outcomes","预期成果"),("research-base","研究基础"))
  let blank=not refs and not parts.any(p=>has(p.first()))
  let line(height,v)=block(width:100%,height:height,above:0pt,below:0pt,v)
  let layer(v,sz:10.5pt,font:zh-serif)=text(font:font,size:sz,top-edge:sz,v)
  let out(i,k)=field(meta.at("outcome"+str(i)+"_"+k,default:""))
  let rows=range(1,8).map(i=>(
    table.cell(align:center+horizon,str(i)),
    ..("name","format","level","date","owner").map(k=>table.cell(align:left+top,out(i,k))),
  )).flatten()
  let grid=table(columns:(41.8pt,148.85pt,70.85pt,70.9pt,63.75pt,56.7pt),
    rows:(30.75pt,31.05pt,31.5pt,31.5pt,31.5pt,31.5pt,31.5pt,31.5pt),stroke:(x:1.5pt,y:1.5pt),inset:(x:5.4pt,y:3pt),align:left+top,
    table.header(
      table.cell(align:center+horizon,[序号]),table.cell(align:center+horizon,[成果名称]),
      table.cell(align:center+horizon,[成果形式]),table.cell(align:center+horizon,[成果等级]),
      table.cell(align:center+horizon,[完成时间]),table.cell(align:center+horizon,[负责人]),
    ),..rows)
  let title-row=layer([课题名称：#field(title)],sz:14pt,font:zh-sans)
  let guide-row=layer([课题指南方向性条目：#field(guide)],sz:14pt,font:zh-sans)
  let boxed-line(v)=block(width:100%,height:calc.max(30.75pt,measure(block(width:442pt,v)).height+10pt),
    above:0pt,below:0pt,sticky:true,stroke:(left:1.5pt,right:1.5pt,bottom:.75pt),inset:(x:5.45pt,top:8pt),v)
  v(7pt)
  line(33.6pt,pad(left:18.8pt,layer([附件2],sz:16pt,font:zh-fangsong)))
  line(26.7pt,align(center,text(font:zh-serif,size:20pt,weight:"bold",top-edge:20pt)[黄炎培职业教育思想研究规划课题活页]))
  box(width:100%,height:0pt,stroke:(bottom:.5pt))
  boxed-line(title-row)
  boxed-line(guide-row)
  block(width:100%,height:30.75pt,above:0pt,below:0pt,sticky:true,stroke:(left:1.5pt,right:1.5pt,bottom:.75pt),
    inset:(top:8pt),align(center,layer([预期研究成果],sz:14pt,font:zh-sans)))
  grid
  let ind(v)=pad(left:21pt,v)
  let note(h,v,dx:0pt)=line(h,move(dx:dx,layer(v,font:zh-kai)))
  let pre={
    line(30pt,ind([本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版]))
    line(30pt,[清晰。除“研究基础”外，本表与《申报书》表三内容一致。总字数不超过9000])
    line(if blank{30pt}else{22pt},[字。])
  }
  let frame(h,v,cap:none)=block(width:100%,height:h,above:0pt,below:0pt,breakable:not blank,
    stroke:(top:cap,left:1.5pt,right:1.5pt,bottom:1.5pt),inset:(x:5.45pt,top:11pt,bottom:8pt),v)
  if blank {
    frame(271.5pt,{
      pre
      line(30pt,ind([#strong[1.选题依据：]选题背景及拟解决的问题；国内外相关研究动态综述；本课题的学]))
      line(30pt,[术价值和应用价值等。])
      line(30pt,ind([#strong[2.研究内容：]本课题的研究对象、总体框架、重点难点、主要目标等。]))
      line(30pt,ind([#strong[3.思路方法：]本课题研究的基本思路、具体研究方法、研究计划及其可行性等。]))
      line(30pt,ind([#strong[4.创新之处：]在学术思想、学术观点、研究方法等方面的特色和创新。]))
      line(12pt,ind([#strong[5.预期成果：]成果形式、使用去向及预期社会效益等。]))
    })
    pagebreak(weak:true)
    frame(541.5pt,cap:1.5pt,{
      line(27.6pt,ind([#strong[6.研究基础：]课题负责人前期相关代表性研究成果、核心观点等。]))
      line(12pt,ind([#strong[7.参考文献：]开展本课题研究的主要中外参考文献。]))
    })
  } else {
    frame(auto,{
      pre
      for (i,(k,h)) in parts.enumerate(){
        block(above:0pt,below:7pt,sticky:has(k),ind(strong(str(i+1)+"."+h+"：")))
        if has(k){val(k);parbreak()}
      }
      block(above:0pt,below:7pt,sticky:refs,ind(strong[7.参考文献：]))
      if refs{render-bib(val("bibliography"),size:12pt,leading:7pt,entry-spacing:7pt)}
    })
  }
  v(12pt)
  block(width:100%,above:0pt,below:0pt,breakable:false,{
    note(23.5pt,[说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资],dx:24.8pt)
    note(23.5pt,[格。],dx:-17.2pt)
    note(23.5pt,[2.课题名称要与《申报书》一致，一般不加副标题。前期相关代表性研究成果限报5],dx:56.2pt)
    note(23.5pt,[项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，],dx:18.8pt)
    note(23.5pt,[#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。]申报人承担的已结项或在],dx:18.8pt)
    note(10.5pt,[研项目、与本课题无关的成果等不能作为前期成果填写。申报人的前期成果不列入参考文献。],dx:18.8pt)
  })
}
