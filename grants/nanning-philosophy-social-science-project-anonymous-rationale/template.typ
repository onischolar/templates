#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:445pt,get(k))).height > .1pt
  let title=meta.at("title",default:"")
  let refs=slots.at("bib_entries",default:()).len()>0
  let row=(("rationale","选题依据","国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独到学术价值和应用价值等。"),("body","研究内容","本课题的研究对象、总体框架、重点难点、主要目标等。"),("innovation","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。"),("outcomes","预期成果","成果形式、使用去向及预期社会效益等。（略写）"),("bibliography","参考文献","开展本课题研究的主要中外参考文献。（略写）"))
  let blank=not refs and not row.any(e=>has(e.first()))
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  let sans=latin-sans.slice(0,2)+zh-sans
  let title-font=latin-serif.slice(0,2)+zh-sans
  let fs=latin-serif.slice(0,2)+zh-fangsong
  set document(title:if title in ("",none) {"南宁市哲学社会科学研究课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(top:78pt,bottom:65pt,left:69.5pt,right:69.48pt),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",fill:black,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:1.7pt,spacing:1.7pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(sticky:true,above:1.7pt,below:1.7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:445pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:29.25pt,above:0pt,below:0pt,pad(left:20.6pt,text(font:fs,size:16pt,top-edge:16pt)[附件3]))
  block(width:100%,height:31.8pt,above:0pt,below:0pt,align(center,text(font:title-font,size:18pt,top-edge:18pt)[2026 年南宁市哲学社会科学研究课题]))
  block(width:100%,height:28pt,above:0pt,below:0pt,align(center,text(font:sans,size:18pt,top-edge:18pt)[论证活页]))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(left:20.6pt,right:20.6pt,top:0pt,bottom:14pt),text(font:sans,size:16pt,top-edge:16pt,weight:"bold")[课题名称：#if title!=none{title}])
  let head(i,label)=text(weight:"bold")[#(str(i)+(if i<=2{". "}else{"．"})+"["+label+"]")]
  let content-body={
    if blank {
      let guide-line(x,height,c)=block(width:100%,above:0pt,below:0pt,height:height,place(dx:x,block(width:460pt,text(tracking:if x==21pt {-.52pt}else if x==0pt and height==21.5pt {-.70pt}else{0pt},c))))
      guide-line(21pt,13.7pt,strong[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层])
      guide-line(0pt,21.5pt,strong[次分明，内容翔实，排版规范。本表与《申请书》表二内容一致。总字数不超过3000字。])
      guide-line(16.7pt,13.7pt,[#head(1,"选题依据") 国内外相关研究的学术史梳理及研究动态；本课题相对于已有研])
      guide-line(0pt,13.7pt,[究的独到学术价值和应用价值等。])
      for (i,(_,label,prompt)) in row.enumerate().slice(1){guide-line(16.7pt,13.7pt,[#head(i+1,label) #prompt])}
    } else {
      for (i,(k,label,_)) in row.enumerate(){
        let present=if k=="bibliography"{refs or has(k)}else{has(k)}
        block(width:100%,above:4pt,below:1.7pt,sticky:present,pad(left:16.7pt,head(i+1,label)))
        if present {if k=="bibliography"{render-bib(get(k),size:12pt,leading:1.7pt,entry-spacing:1.7pt)}else{get(k)}}
      }
    }
  }
  block(width:100%,height:if blank{355.4pt}else{auto},above:0pt,below:0pt,breakable:not blank,stroke:.5pt,inset:(left:5.5pt,right:5.5pt,top:7.15pt,bottom:7pt),content-body)
  block(width:100%,above:3.4pt,below:0pt,breakable:false,inset:(left:20.6pt,right:14pt),
    {set text(font:kai,size:10.5pt,top-edge:10.5pt);set par(leading:6.5pt,spacing:6.5pt,justify:false)
     [注：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
     par[ #h(21pt)2.课题论证用最适合的字号和行间距排版。]
    })
}
