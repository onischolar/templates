#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"a4",margin:(left:67.8pt,right:67.8pt,top:56.7pt,bottom:65.8pt),header:none,
    footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))),footer-descent:52%)
  set text(font:zh-serif,lang:"zh",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:448.8pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:448.8pt,raw(k))).height>.1pt
  let ptitle=meta.at("project_title",default:"")
  let vv=meta.at("title",default:"")
  let title=if ptitle in (none,""){if vv in (none,""){""}else{vv}}else{ptitle}
  set document(title:title,author:())
  let rows=(
    ("basis",[选题依据],[国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值和应用价值等。]),
    ("body",[研究内容],[本课题的研究对象、总体框架、重点难点、主要目标等。]),
    ("methods",[思路方法],[本课题研究的基本思路、具体研究方法、研究计划及其可行性等。]),
    ("innovation",[创新之处],[在学术思想、学术观点、研究方法等方面的特色和创新。]),
    ("outcomes",[预期成果],[成果形式、使用去向及预期社会效益或经济效益等。]),
    ("foundation",[研究基础],[课题负责人前期相关研究成果、核心观点及社会评价等。]),
    ("bibliography",[参考文献],[开展本课题研究的主要中外参考文献。]),
  )
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let blanks=not refs and not rows.any(r=>has(r.first()))
  let body={
    {
      set text(size:10.5pt)
      set par(first-line-indent:21pt,leading:20.7pt,spacing:20.7pt,justify:false)
      [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申报书》表 2 内容一致，总字数不超过 7000 字。]
      parbreak()
    }
    v(20pt)
    for (i,(k,l,hint)) in rows.enumerate(){
      block(sticky:true,above:0pt,below:0pt,{
        h(16.7pt);[#(i+1)#(if i < 2 {"."}else{"．"}) #strong[\[#l\]] #hint]
      })
      if k=="bibliography" and refs{render-bib(raw(k),size:12pt,leading:8pt,entry-spacing:8pt)}
      else if has(k){block(above:4pt,below:5pt,raw(k))}
      v(8pt)
    }
  }
  let codebox(w,label)=table(columns:w,rows:32.2pt,stroke:1pt,inset:0pt,align:center+horizon,text(size:10.5pt,label),[])
  block(width:100%,height:88.65pt,above:0pt,below:0pt,{
    place(top+left,dx:6.7pt,dy:.5pt,codebox((70.8pt,81pt),[课题登记号]))
    place(top+right,dx:-6.7pt,dy:.5pt,codebox((63pt,87.6pt),[课题序号]))
    place(top+center,dy:54.1pt,text(font:zh-serif,size:15pt,weight:"bold")[生态化教育研究中心课题论证活页])
  })
  block(width:100%,above:0pt,below:0pt,stroke:(top:.5pt,left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:8.5pt,bottom:8.2pt),
    text(font:zh-sans,size:15pt)[课题名称：#title])
  if blanks{
    block(width:100%,height:598.5pt,above:0pt,below:0pt,breakable:false,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:18.9pt,bottom:5pt),body)
  }else{
    block(width:100%,above:0pt,below:0pt,breakable:true,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:18.9pt,bottom:5pt),body)
  }
  if blanks{
    pagebreak(weak:true)
    block(width:100%,height:271.95pt,above:0pt,below:0pt,stroke:.5pt,[])
  }
  block(width:100%,above:0pt,below:0pt,breakable:false,inset:(x:3.2pt,top:3.05pt),text(font:zh-kai,size:10.5pt,{
    set par(leading:4.5pt,spacing:4.5pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak()
    set par(first-line-indent:21pt)
    [2.课题名称要与《申报书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申报人承担的已结项或在研课题、与本课题无关的成果等不能作为前期成果填写。申报人的前期成果不列入参考文献。]
  }))
}
