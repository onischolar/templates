#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let first="2026年度教育部高校思想政治工作创新发展中心"
  let second="（武汉东湖学院）专项研究课题论证活页"
  let name=first+second
  let fields=(("rationale","选题依据","国内外相关研究的学术史梳理及研究动态（略写）、本课题相对于已有研究的独到学术价值和应用价值等。"),("body","研究内容","本课题的研究对象、框架思路、重点难点、主要目标、研究计划及其可行性等。（框架思路要列出研究提纲或目录）"),("innovation","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。"),("outcomes","预期成果","成果形式、使用去向及预期社会效益等。（略写）"),("basis","研究基础","课题负责人前期相关代表性研究成果、核心观点等。（略写）"),("bibliography","参考文献","开展本课题研究的主要中外参考文献。（不超过10项）"))
  let blank=not refs and not fields.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.7pt,top:57pt,bottom:57pt),header:none,footer:none,
    foreground:pdf.artifact(place(top+left,dy:802pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))))
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:493pt,it)).height <= 180pt{block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:141.4pt,above:0pt,below:0pt,{
    place(top+left,dx:324.6pt,table(columns:(63pt,87.6pt),rows:(31.7pt,),align:center+horizon,inset:0pt,stroke:.5pt,text(size:10.5pt)[项目序号],[]))
    place(top+left,dy:60pt,block(width:100%,align(center,text(size:18pt,top-edge:18pt,weight:"bold",first))))
    place(top+left,dy:106.8pt,block(width:100%,align(center,text(size:18pt,top-edge:18pt,weight:"bold",second))))
  })
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.5pt,top:6.7pt,bottom:10pt),stroke:.5pt,{
    set text(font:hei,size:15pt,top-edge:15pt)
    [课题名称：#if title!=none{title}]
  })
  let section(i,label)=text(weight:"bold")[#(str(i)+". ["+label+"]")]
  let story={
    if blank{
      block(width:100%,height:40pt,above:0pt,below:0pt,[#h(16.6pt)本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”外，本表与《申报书》表二内容一致，总字数不超过5000字。])
      for (i,(_,label,prompt)) in fields.enumerate(){
        block(width:100%,height:if i < 2{40pt}else{20pt},above:0pt,below:0pt,[#h(16.6pt)#section(i+1,label) #prompt])
      }
    }else{
      for (i,(k,label,_)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:8pt,below:8pt,sticky:present,section(i+1,label))
        if present{if k=="bibliography"{render-bib(get(k),size:12pt,leading:8pt,entry-spacing:8pt)}else{get(k)}}
      }
    }
  }
  let short=measure(story,width:493pt).height <= 481.45pt
  block(width:100%,height:if short{491.65pt}else{auto},above:0pt,below:0pt,breakable:not short,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:3.2pt,bottom:7pt),story)
  block(width:100%,above:9.4pt,below:0pt,breakable:true,{
    set text(font:kai,size:10.5pt,top-edge:10.5pt)
    set par(leading:20.7pt,spacing:20.7pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    block(width:100%,above:20.7pt,below:0pt,breakable:true,inset:(x:25.3pt),[
      #h(10.5pt)2.课题名称要与《申报书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，*不得填写作者姓名、单位、刊物或出版社名称、发表时间或期刊等。*申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。
    ])
  })
}
