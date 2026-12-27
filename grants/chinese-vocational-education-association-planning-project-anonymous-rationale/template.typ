#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:452pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let name="中华职业教育社2026 年度规划课题申报活页"
  let data=(("rationale","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。"),("body","研究内容","本课题的研究对象、主要目标、重点难点、研究计划及其可行性等。（框架思路要列出提纲或目录）"),("methods","思路方法","本课题研究的基本思路、技术路线、研究方法、可行性等。"),("innovation","创新之处","在学术观点、研究方法等方面的特色和创新。"),("outcomes","预期成果","成果形式、转化及预期学术价值和社会效益等。（略写）"),("basis","研究基础","申请人前期相关代表性研究成果、核心观点等。（略写）"),("bibliography","参考文献","开展本课题研究的主要中外参考文献。（略写）"))
  let blank=not refs and not data.any(row=>has(row.first()))
  let fs=latin-serif.slice(0,2)+zh-fangsong
  let song=latin-serif.slice(0,2)+zh-serif
  let sans=latin-sans.slice(0,2)+zh-sans
  set document(title:if title in (none,""){name}else{title},author:())
  set page(paper:"a4",margin:(left:69.05pt,right:63.35pt,top:110pt,bottom:68pt),header:none,footer:none,numbering:none)
  set text(font:fs,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set table(align:left+top)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading: set text(size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:451pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none{block(above:gap,below:gap,it)}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:48.4pt,above:0pt,below:0pt,pad(left:10.35pt,text(font:sans,size:16pt,top-edge:16pt)[附件2]))
  block(width:100%,height:58.02pt,above:0pt,below:0pt,align(center,text(font:song,size:22pt,top-edge:22pt,weight:"bold",tracking:.49pt,name)))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(left:5.35pt,right:5.35pt,top:4.4pt,bottom:7.37pt),stroke:(top:1.44pt,left:1.44pt,right:1.44pt,bottom:.48pt),text(font:sans,size:15pt,top-edge:15pt)[课题名称：#if title!=none{title}])
  let head(i,label)=text(weight:"bold")[#(str(i)+"．["+label+"]")]
  let story={
    if blank {
      let line-slot(dx,c)=block(width:100%,height:18pt,above:0pt,below:0pt,place(dx:dx,block(width:465pt,c)))
      line-slot(26.4pt,strong[本活页参照以下提纲撰写，突出目标导向、问题意识、要求逻辑清晰，层])
      line-slot(0pt,strong[次分明，内容翔实。除“研究基础”外，本表与《申报书》表三内容一致，总])
      line-slot(0pt,strong[字数不超过7000字。])
      line-slot(26.4pt,[#head(1,"选题依据")#h(9pt)国内外相关研究的学术史梳理及研究进展（略写）；相对])
      line-slot(26.4pt,[于已有研究的独到学术价值和应用价值。])
      line-slot(26.4pt,[#head(2,"研究内容")#h(9pt)本课题的研究对象、主要目标、重点难点、研究计划及其])
      line-slot(26.4pt,[可行性等。（框架思路要列出提纲或目录）])
      for (i,(_,label,prompt)) in data.enumerate().slice(2){line-slot(26.4pt,[#head(i+1,label)#h(9pt)#prompt])}
    } else {
      for (i,(k,label,_)) in data.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:6pt,below:6pt,sticky:present,pad(left:26.4pt,head(i+1,label)))
        if present {if k=="bibliography"{render-bib(get(k),size:12pt,leading:6pt,entry-spacing:6pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{397.98pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:(left:1.44pt,right:1.44pt,bottom:1.44pt),inset:(left:5.35pt,right:5.35pt,top:2.9pt,bottom:7pt),story)
  block(width:100%,above:1.9pt,below:0pt,breakable:false,{
    let note-line(dx,c)=block(width:100%,height:16pt,above:0pt,below:0pt,place(dx:dx,block(width:430pt,c)))
    note-line(10.35pt,[说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息。])
    note-line(49.75pt,[2.课题名称要与《申报书》一致，一般不加副标题。前期相关代表性研])
    note-line(61.95pt,[究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报])
    note-line(61.35pt,[告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊])
    note-line(61.35pt,[物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项])
    note-line(61.35pt,[目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成])
    note-line(61.35pt,[果不列入参考文献。])
  })
}
