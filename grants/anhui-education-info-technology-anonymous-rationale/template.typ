#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"a4",margin:(left:87.7pt,right:92.3pt,top:72pt,bottom:72pt),header:none,numbering:none)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:2pt,below:2pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:404.3pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:404.3pt,raw(k))).height>.1pt
  let t=meta.at("project_title",default:"")
  let u=meta.at("title",default:"")
  let title=if t in (none,""){if u in (none,""){""}else{u}}else{t}
  set document(title:title,author:())
  let format-hint=(
    [内容提示：],
    [·选题依据：国内外相关研究的学术史梳理及研究动态，本课题相对于已有研究的独到学术价值和应用价值等。],
    [·研究内容：本课题核心概念的界定、研究目标、主要研究内容（框架思路）、研究对象、重点难点等。],
    [·思路方法：本课题的基本研究思路、研究方法、研究计划。],
    [·创新之处：在理论或实践、研究方法等方面的特色和创新。],
    [·预期成果：主要成果、成果形式、成果推广及预期社会效益等。（略写）],
    [·参考文献：开展本课题研究的主要中外参考文献。（略写）],
    [·限7000字内],
  )
  let note=[
    说明：
    #parbreak()
    #h(32pt)1.活页仅供隐名评审使用，课题名称要与《申请·评审书》一致。
    #parbreak()
    #h(32pt)2.活页文字表述中可以写成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不能填写作者姓名、单位、所属地域、刊物或出版社名称、发表时间或刊期等，统一用xxx代表。已结项或者在研项目、与本课题无关的成果等不能作为前期成果填写。
    #parbreak()
    #h(32pt)3.活页文字表述中不得直接或间接透露个人信息或相关背景资料。否则取消参评资格。
  ]
  let topics=(("basis",[选题依据]),("body",[研究内容]),("methods",[思路方法]),("innovation",[创新之处]),("outcomes",[预期成果]))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let content={
    if title!=""{block(width:100%,above:0pt,below:8pt,sticky:true,strong(title))}
    for (k,l) in topics{
      if has(k){block(width:100%,above:2pt,below:2pt,sticky:true,strong(l));raw(k);parbreak()}
    }
    if refs{
      block(width:100%,above:2pt,below:2pt,sticky:true,strong[参考文献])
      render-bib(raw("bibliography"),size:12pt,leading:3.6pt,entry-spacing:3.6pt)
    }
  }
  block(width:100%,height:171.7pt,above:0pt,below:0pt,{
    place(top+left,dx:2.3pt,dy:4pt,text(font:zh-sans,size:16pt)[附件4])
    place(top+center,dy:69.8pt,text(font:zh-serif,size:22pt,tracking:2pt)[安徽省教育信息技术研究课题])
    place(top+center,dy:126.1pt,text(font:zh-sans,size:18pt)[课题设计论证活页])
  })
  block(width:100%,above:0pt,below:0pt,inset:(left:2.3pt),{
    set par(leading:19.2pt,spacing:19.2pt)
    note
  })
  v(31pt)
  align(center,block(width:426.1pt,above:0pt,below:0pt,{
    let frame=(left:.5pt,right:.5pt,bottom:.5pt)
    block(width:100%,above:0pt,below:0pt,stroke:frame+(top:.5pt),inset:(x:5.4pt,y:2pt),{
      set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt,justify:false)
      align(left+top,{for x in format-hint{x;parbreak()}})
    })
    if title=="" and not refs and not topics.any(x=>has(x.first())){
      block(width:100%,height:96pt,above:0pt,below:0pt,stroke:frame,[])
    }else{
      block(width:100%,above:0pt,below:0pt,breakable:true,stroke:frame+(top:.5pt),inset:(x:5.4pt,y:4pt),align(left+top,content))
    }
  }))
}
