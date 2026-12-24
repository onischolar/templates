#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"a4",margin:(left:45.7pt,right:45.7pt,top:72pt,bottom:72pt),header:none,numbering:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:493pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:493pt,raw(k))).height>.1pt
  let ptitle=meta.at("project_title",default:"")
  let vv=meta.at("title",default:"")
  let title=if ptitle in (none,""){if vv in (none,""){""}else{vv}}else{ptitle}
  set document(title:title,author:())
  let rows=(
    ("basis",[选题依据],[国内外相关研究动态；本课题相对于已有研究的独到学术价值和应用价值等。]),
    ("body",[研究内容],[本课题的研究对象、基本思路、研究方法和总体框架结构等。]),
    ("innovation",[创新之处],[在学术思想、实践应用、研究方法等方面的创新。]),
    ("outcomes",[预期成果],[成果形式、使用去向及预期社会效益等。]),
  )
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let blanks=not refs and not rows.any(r=>has(r.first()))
  let body={
    block(sticky:true,above:0pt,below:0pt,[#h(21pt)#strong[本表参照以下提纲撰写，总字数不超过 3000 字。]])
    v(22.9pt)
    for (i,(k,l,hint)) in rows.enumerate(){
      block(sticky:true,above:0pt,below:0pt,{
        h(21pt);[#(i+1).#strong[\[#l\]]　#hint]
      })
      if has(k){block(above:3pt,below:4pt,raw(k))}
      if k=="basis" and refs{render-bib(raw("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
      v(9.5pt)
    }
  }
  block(width:100%,height:90.65pt,above:0pt,below:0pt,{
    place(top+left,dx:44.4pt,dy:6.6pt,text(font:zh-serif,size:16pt,weight:"bold")[附件 3])
    place(top+center,dy:36.7pt,text(font:zh-serif,size:18pt,weight:"bold")[浙江省高等教育学会课题论证活页])
  })
  block(width:100%,above:0pt,below:0pt,stroke:(top:.5pt,left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:8.5pt,bottom:8.2pt),
    text(font:zh-sans,size:15pt)[课题名称：#title])
  if blanks{
    block(width:100%,height:504.1pt,above:0pt,below:0pt,breakable:false,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:11.1pt,bottom:5pt),body)
  }else{
    block(width:100%,above:0pt,below:0pt,breakable:true,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:11.1pt,bottom:5pt),body)
  }
  block(width:100%,above:0pt,below:0pt,breakable:false,inset:(left:29.4pt,top:3.2pt),text(font:zh-kai,size:10.5pt,{
    set par(leading:5.1pt,spacing:5.1pt)
    [说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消资格。]
    parbreak()
    [#h(36pt)2.课题名称要与《申报书》一致，一般不加副标题。]
  }))
}
