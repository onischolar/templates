#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:493pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="国家开放大学2026年度科研项目论证活页"
  let fields=(("topic","选题说明","选题所研究的具体问题、研究视角和核心概念（300字以内）。"),("rationale","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。"),("body","研究内容","项目研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）"),("innovation","创新之处","在学术观点、研究方法等方面的特色和创新。"),("outcomes","预期成果","成果形式、宣传转化及预期学术价值和社会效益等。（略写）"),("basis","研究基础","综述申请人前期相关研究的核心观点，不得简单罗列研究成果（300字以内）。"),("bibliography","参考文献","开展本项目研究的主要中外参考文献。（略写）"))
  let blank=not refs and not fields.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:if title in ("",none){name}else{title},author:())
  set page(paper:"a4",margin:(left:45.6pt,right:45.6pt,top:78.5pt,bottom:77pt),header:none,footer:none,
    foreground:pdf.artifact(place(top+left,dy:775pt,block(width:210mm,context align(center,text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,[—#counter(page).display("1")—]))))))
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
  block(width:100%,height:169.95pt,above:0pt,below:0pt,{
    place(top+left,dx:44.4pt,dy:1.5pt,text(font:hei,size:16pt,top-edge:16pt)[附件3])
    place(top+left,dx:316.15pt,dy:48.2pt,block(width:158.1pt,height:31.25pt,stroke:.5pt,{
      place(top+left,dy:-.4pt,line(length:158.1pt,stroke:1.4pt))
      place(top+left,dx:42.6pt,line(angle:90deg,length:31.25pt,stroke:.5pt))
      place(top+left,dx:5.3pt,dy:5.7pt,text(size:10.6pt,top-edge:10.6pt)[登记号])
    }))
    place(top+left,dy:119.3pt,block(width:100%,align(center,text(size:22pt,top-edge:22pt,weight:"bold",tracking:-.2pt,name))))
  })
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(x:5.4pt,top:8.4pt,bottom:8.5pt),stroke:.5pt,{
    set text(font:hei,size:15pt,top-edge:15pt)
    [项目名称：#if title!=none{title}]
  })
  let section(i,label)=text(weight:"bold")[#(str(i)+". ["+label+"]")]
  let story={
    if blank{
      block(width:100%,height:34.2pt,above:0pt,below:0pt,{
        set text(size:10.6pt,top-edge:10.6pt)
        set par(leading:5pt,spacing:5pt)
        [#h(21.1pt)本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表除第6项研究基础外，其他内容应与《申请书》表二内容一致，总字数不超过7000字。]
      })
      for (i,(_,label,prompt)) in fields.enumerate(){
        grid(columns:(91.1pt,1fr),column-gutter:0pt,align:left+top,
          pad(left:19.1pt,section(i+1,label)),text(prompt))
        v(8pt)
      }
    }else{
      for (i,(k,label,_)) in fields.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:8pt,below:8pt,sticky:present,section(i+1,label))
        if present{if k=="bibliography"{render-bib(get(k),size:12pt,leading:8pt,entry-spacing:8pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{363.6pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.4pt,top:10.5pt,bottom:7pt),story)
  block(width:100%,above:2.7pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.6pt,top-edge:10.6pt)
    set par(leading:5pt,spacing:5pt)
    block(width:100%,inset:(left:18.9pt,right:16pt),above:0pt,below:0pt,[
      说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。 #linebreak()
      #h(36.1pt)2.项目名称要与《申请书》一致，一般不加副标题。*申请人的前期成果不列入参考文献。* #linebreak()
      #h(25.5pt)*3.研究基础不得出现成果名称或项目名称、作者或负责人姓名、单位、刊物或出版社名称、* #linebreak()
      #h(25.5pt)*发表时间或刊期等。* #linebreak()
      #h(36.1pt)4.本表用A4版面排版，一般为8个页面。正文请用合适字号行距排版，各级标题可用黑体字。 #linebreak()
      #h(25.5pt)可加页。
    ])
  })
}
