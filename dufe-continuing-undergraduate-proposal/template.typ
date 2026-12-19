#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let nm=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let fa=zh-fangsong
  let paint(c,n:12pt,f:face,w:"regular",l:18pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:i,leading:l - n,spacing:l - n,justify:false);c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  set document(title:meta.title,author:nm)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>block(above:6pt,below:5pt,sticky:true,paint(it,n:12pt,f:hei,w:"bold",l:18pt))
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)

  let sheet=(paper:"a4",margin:(top:20mm,bottom:20mm,left:20mm,right:20mm),header:none,footer:none,numbering:none)
  page(..sheet,{
    v(77pt);ce([东北财经大学高等学历继续教育本科毕业论文],n:16pt,w:"bold",l:22pt)
    v(102pt);ce([开 题 报 告],n:56pt,f:hei,w:"bold",l:64pt);v(132pt)
    let values=(([作　　者],nm.join("、")),([专　　业],g("major")),([指导教师],p("advisor")))
    align(center,grid(columns:(26mm,78mm),column-gutter:4mm,row-gutter:23pt,align:center+bottom,
       ..values.map(((k,c))=>(paint(k,n:16pt,f:hei,w:"bold",l:22pt),
         block(width:78mm,stroke:(bottom:.5pt),inset:(bottom:1pt),paint(c,n:16pt,f:zh-kai,l:22pt)))).flatten()))
  })
  set page(..sheet)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  table(columns:(26mm,1fr),stroke:.6pt,inset:(x:8pt,y:9pt),align:left+horizon,
    paint([论文题目],w:"bold"),paint(meta.title))
  let part(k,c)=block(width:100%,breakable:true,stroke:(x:.6pt,bottom:.6pt),above:0pt,below:0pt,inset:(x:9pt,y:10pt),{
    block(sticky:true,above:0pt,below:7pt,paint(k,n:12pt,l:22pt))
    if c==[]{v(38pt)}else{c}
  })
  part([一、选题意义及国内外研究现状综述],slots.body)
  part([二、选题研究目标、研究内容和拟解决的关键性问题],q("goals"))
  part([三、拟采取的研究方法、试验方案及其可行性分析],q("method"))
  part([四、选题的创新性],q("innovation"))
  part([五、写作提纲],q("outline"))
  if q("bibliography") not in ([],none){part([主要参考文献],render-bib(q("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt))}

}
