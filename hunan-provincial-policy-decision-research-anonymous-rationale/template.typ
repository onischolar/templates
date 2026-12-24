#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=432.8pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let kai=latin-serif.slice(0,2)+zh-kai
  let title=meta.at("title",default:"")
  let get(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{get(k) not in ([],none) and measure(block(width:W - 10.8pt,get(k))).height>.1pt}
  let rows=(
    ("1.","选题依据","国内外相关研究的学术史梳理及研究动态，本课题相对于已有研究的独到学术价值和应用价值等。","rationale"),
    ("2.","研究内容","本课题的研究对象、总体框架、重点难点、主要目标等。","body"),
    ("3.","思路方法","本课题研究的基本思路、具体研究方法、研究计划及其可行性等。","methods"),
    ("4.","创新之处","在决策参考、研究方法、学术观点等方面的特色和创新。","innovation"),
    ("5.","预期成果","成果形式、使用去向及预期社会效益等。","outcomes"),
    ("6.","研究基础","课题负责人前期相关研究成果、核心观点等。","research-basis"),
    ("7.","参考文献","开展本课题研究的主要中外参考文献。","bibliography"),
  )
  let filled=rows.any(r=>has(r.last()))
  set document(title:if title in (none,""){"中共湖南省委政策研究室决策咨询研究课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:79.4pt,right:65.2pt,top:108pt,bottom:73pt),header:none,footer:none)
  set text(font:fang,size:14pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:14pt,spacing:14pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:fang,size:14pt,weight:"bold")
  show heading:set block(sticky:true,above:14pt,below:14pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dy:3.7pt,text(font:fang,size:16pt)[附件3:])
  place(top+left,dy:33pt,block(width:100%,above:0pt,below:0pt,align(center,{
    set text(font:song,size:22pt,weight:"bold")
    set par(leading:11pt)
    [中共湖南省委政策研究室#linebreak()2026 年决策咨询研究课题论证活页]
  })))
  v(129.2pt)
  let name={set text(font:hei,size:15pt);set par(leading:5pt,spacing:5pt);[课题名称：#if title!=none{title}]}
  let name-h=calc.max(50pt,measure(block(width:W - 10.8pt,name)).height+23pt)
  pad(left:10.4pt,{
    block(width:W,height:name-h,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.4pt),align(left+horizon,name))
    block(width:W,height:if filled{auto}else{528.1pt - name-h},breakable:filled,above:0pt,below:0pt,
      stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(left:5.4pt,right:5.4pt,top:5.1pt,bottom:7pt),{
      text(font:kai,weight:"bold")[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申请书》表一、二内容一致，总字数不超过3000字。]
      parbreak()
      v(7.8pt)
      for (n,t,b,k) in rows {
        if has(k){
          heading([#n\[#t\]],level:1,numbering:none,outlined:false)
          if k=="bibliography"{render-bib(get(k),size:14pt,leading:14pt)}else{get(k);parbreak()}
        }else{
          [#strong([#n\[#t\]]) #b];parbreak()
        }
      }
    })
  })
  pagebreak()
  block(width:100%,above:0pt,below:0pt,inset:(top:4.3pt,right:12.6pt),align(center,text(font:song,size:22pt,weight:"bold")[填写说明]))
  v(54.5pt)
  block(above:0pt,below:0pt,{
    set text(font:kai,size:16pt)
    set par(leading:15.2pt,spacing:15.2pt,first-line-indent:0pt)
    h(32pt);[1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。];parbreak()
    h(21pt);[2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。];parbreak()
    h(32pt);[3.本表用 A4 规格页面，左侧装订。]
  })
}
