#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let titles=meta.at("title",default:"")
  set document(title:titles,author:())
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if ("body","rationale","principal-achievements","member-achievements","bibliography").any(k=>has-note(s(k))){14pt}else{0pt}
  set page(paper:"a4",margin:(left:73.7pt,right:70.8pt,top:90.7pt,bottom:92pt+reserve),
    background:context {
      let odd=calc.odd(counter(page).get().first())
      place(top+left,dx:if odd {316.8pt}else{73.8pt},dy:750.5pt,text(font:zh-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,[— #counter(page).display("1") —]))
    })
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",overhang:false)
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let role=latin-serif.slice(0,2)+zh-sans
  block(width:100%,height:31.55pt,above:0pt,below:0pt,inset:(top:5pt),text(font:role,size:16pt,top-edge:16pt)[附件8])
  pad(left:-5.4pt,align(left,block(width:209.6pt,table(columns:(86.6pt,123pt),rows:(31.3pt,),stroke:.5pt,inset:2pt,align:center+horizon,
    text(font:zh-serif,size:14pt,top-edge:14pt)[项目序号],[]))))
  v(19.5pt)
  block(width:100%,height:38.8pt,above:0pt,below:0pt,align(center,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[海南省高等学校科学研究项目论证活页]))
  let prompt=block(sticky:true,above:0pt,below:5pt,{
    let line0(t,indent:0pt)=context {
      let tt=text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,t)
      let w=measure(box(tt)).width+1pt
      let avail=439.8pt - indent
      block(height:17pt,above:0pt,below:0pt,pad(left:indent,scale(x:if w>avail {avail / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,tt))))
    }
    line0([1.本项目研究现状分析、研究意义。2.本项目研究的主要内容、拟解决的问题、具],indent:21pt)
    line0([体实施计划、可行性分析、研究方法和创新之处、预期成果。3.前期相关研究成果，开])
    line0([展本课题研究的主要参考文献。限4000字以内。])
  })
  let notes=block(width:100%,above:0pt,below:0pt,{
    set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
    set par(leading:4.5pt,spacing:4.5pt)
    [#strong[说明：]1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。表格第一行项目序号无需填写。]
    par(first-line-indent:31.5pt)[2.课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只能填写成果名称、成果形式（如论文、著作、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或期刊等]。与本课题研究无关的成果、承担的各类项目等不能作为前期成果填写。课题负责人和参加者的成果分开填写，合作者注明作者排序。成果名称、成果形式等须与《申请书》一致。申请人的前期研究成果不列入参考文献。]
    par(first-line-indent:31.5pt)[3.本表须用A3纸双面印制，控制在4个A4版面为宜。#strong[请用合适的字体字号和行距排版。]]
  })
  context {
    let natural-title=measure(block(width:439.8pt,[#text(font:role,size:16pt)[课题名称：]#text(size:16pt,titles)])).height
    let title-height=if natural-title > 20pt {calc.max(24.5pt,natural-title+14pt)}else{24.5pt}
    block(width:100%,height:title-height,stroke:.5pt,inset:(x:5.5pt,top:2pt,bottom:6pt),above:0pt,below:0pt,[#text(font:role,size:16pt,top-edge:16pt)[课题名称：]#text(size:16pt,titles)])
    let c={
      prompt
      for k in ("rationale","body") {if s(k)!=[] {s(k);parbreak()}}
      if s("principal-achievements")!=[] {block(sticky:true,above:5pt,text(weight:"bold")[课题负责人前期相关成果]);s("principal-achievements")}
      if s("member-achievements")!=[] {block(sticky:true,above:5pt,text(weight:"bold")[参加者前期相关成果]);s("member-achievements")}
      if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:5pt,render-bib(s("bibliography")))}
    }
    let natural=measure(block(width:439.8pt,c)).height+12pt
    let h=calc.max(150pt,367.5pt - (title-height - 24.5pt))
    block(width:100%,height:if natural>h {auto}else{h},stroke:.5pt,breakable:natural>h,inset:(x:5.5pt,top:4.5pt,bottom:7.5pt),above:0pt,below:0pt,c)
    v(4pt)
    notes
  }
}
